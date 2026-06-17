using System;
using System.IO;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Barotrauma;
using Barotrauma.Networking;

namespace AI_NPCs
{
    static class SendOgg
    {
        public const string MSG_BOT_TTS_OGG = "BotTTSOgg";
        public const string MSG_BOT_SOUNDEFFECT_OGG = "BotSoundEffectOgg";

        // Sub-protocol inside the LuaCs message.
        private const byte KIND_START = 0x01;
        private const byte KIND_DATA  = 0x02;
        private const byte KIND_END   = 0x03;

        // Send a finished OGG file to all clients.
        public static void SendOggToClients(Character bot, string path, bool radio, bool speech, bool debug = true)
        {
            var clients = GameMain.Server?.ConnectedClients;
            //LuaCsLogger.LogMessage($"clients={clients.Count}");
            if (bot == null || clients == null || clients.Count == 0) return;
            byte[] ogg = System.IO.File.ReadAllBytes(path);
            ushort botId = (ushort)bot.ID;
            string message_type = speech ? MSG_BOT_TTS_OGG : MSG_BOT_SOUNDEFFECT_OGG;
            
            // START
            {
                var m = (WriteOnlyMessage)GameMain.LuaCs.Networking.Start(message_type);
                m.WriteByte(KIND_START);
                m.WriteUInt16(botId);
                m.WriteInt32(ogg.Length);
                m.WriteByte((byte)(radio ? 1 : 0));   // 1=radio, 0=local
                GameMain.LuaCs.Networking.Send(m, null, DeliveryMethod.Reliable);
            }

            // DATA (chunked)
            const int CHUNK = 900;
            for (int off = 0, seq = 0; off < ogg.Length; off += CHUNK, seq++)
            {
                int n = Math.Min(CHUNK, ogg.Length - off);
                var m = (WriteOnlyMessage)GameMain.LuaCs.Networking.Start(message_type);
                m.WriteByte(KIND_DATA);
                m.WriteUInt16(botId);
                m.WriteInt32(seq);
                m.WriteInt32(n);
                m.WriteBytes(ogg, off, n);
                GameMain.LuaCs.Networking.Send(m, null, DeliveryMethod.Reliable);
            }

            // END
            {
                var m = (WriteOnlyMessage)GameMain.LuaCs.Networking.Start(message_type);
                m.WriteByte(KIND_END);
                m.WriteUInt16(botId);
                GameMain.LuaCs.Networking.Send(m, null, DeliveryMethod.Reliable);
            }
        }

        public static void ConvertOpusToOggAndSendToClients(Character character, string saveDirectory, bool radio, bool debug, bool speech, float volume = 1.0f)
        {
            if (character == null || character.Removed)
            {
                Utils.LogError($"[TTSHelper] Invalid character.");
                return;
            }

            string characterDir = Utils.GetCharacterDirectory(saveDirectory, character);
            Directory.CreateDirectory(characterDir);

            string inputPath = Path.Combine(characterDir, "LastMessage.opus");
            string outputPath = Path.Combine(characterDir, "LastMessage.ogg");
            string exePath = Path.Combine(Plugin.ModDir, "Whisper", "ffmpeg");

            if (!File.Exists(inputPath))
            {
                Utils.LogError($"[FFmpeg] Input file not found: {inputPath}");
                return;
            }

            //string arguments = $"-y -i \"{inputPath}\" -ac 1 -ar 44100 -c:a libvorbis \"{outputPath}\"";
            string arguments = $"-hide_banner -nostats -loglevel info -y -i \"{inputPath}\" -map 0:a:0 -vn -sn -dn -ac 1 -ar 44100 -c:a libvorbis -q:a 3 \"{outputPath}\"";

            new System.Threading.Thread(() =>
            {
                string output = "";
                string error = "";
                bool errored = false;

                Utils.LogMessage($"[FFmpeg] Starting conversion:\n{arguments}", debug);

                ReflectionProcessRunner.StartProcess(debug,
                    exePath,
                    arguments,
                    onExit: () =>
                    {
                        // Delete the original .opus file.
                        if (File.Exists(inputPath))
                        {
                            File.Delete(inputPath);
                        }

                        if (!errored && File.Exists(outputPath))
                        {
                            try
                            {
                                SendOggToClients(character, outputPath, radio, speech, debug);
                                GameMain.LuaCs.Timer.Wait(__ =>
                                {
                                    try { if (File.Exists(outputPath)) File.Delete(outputPath); } catch { }
                                }, 2000);
                            }
                            catch (Exception ex)
                            {
                                Utils.LogError($"[BOT-TTS][SV] Send failed: {ex.Message}");
                            }
                        }
                        else
                        {
                            Utils.LogError($"[FFmpeg] Output file missing after conversion!");
                        }
                    },
                    onOutput: data =>
                    {
                        output += data + "\n";
                        Utils.LogMessage($"[FFmpeg stdout] {data}", debug);
                    },
                    onError: data =>
                    {
                        if(data.Contains("error") || data.Contains("Error"))
                        {
                            Utils.LogError($"[FFmpeg stderr] {data}");
                            errored = true;
                        }
                        else
                        {
                            error += data + "\n";
                            Utils.LogMessage($"[FFmpeg stderr] {data}", debug);
                        }
                    }
                );
            }).Start();
        }
    }
}