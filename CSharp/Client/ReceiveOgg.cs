using Barotrauma;
//using Barotrauma.Items;
//using Barotrauma.Items.Components;
//using Barotrauma.Sounds;
using Barotrauma.Networking;
using System;
using System.Collections.Generic;
using System.IO;
//using System.Threading;
//using Microsoft.Xna.Framework;

namespace AI_NPCs
{
    static class ReceiveOgg
    {
        class Accum
        {
            public System.IO.MemoryStream Ms = new System.IO.MemoryStream(64 * 1024);
            public int Expected;
            public int Got;
            public bool Radio;
        }

        static readonly Dictionary<ushort, Accum> acc = new();

        // Keep these in sync with the server sender
        const byte KIND_START = 0x01;
        const byte KIND_DATA  = 0x02;
        const byte KIND_END   = 0x03;

        public static void Handle(IReadMessage inc, bool debug)
        {
            byte kind = inc.ReadByte();

            if (kind == KIND_START)
            {
                ushort id = inc.ReadUInt16();
                int total = inc.ReadInt32();
                bool radio = inc.ReadByte() != 0;
                acc[id] = new Accum { Expected = total, Radio = radio };
                Utils.LogMessage($"[BOT-TTS][CL] START id={id} total={total}");
            }
            else if (kind == KIND_DATA)
            {
                ushort id = inc.ReadUInt16();
                int seq = inc.ReadInt32();
                int n = inc.ReadInt32();
                byte[] chunk = inc.ReadBytes(n);

                if (!acc.TryGetValue(id, out var a))
                    acc[id] = a = new Accum();

                a.Ms.Write(chunk, 0, chunk.Length);
                a.Got += n;
            }
            else if (kind == KIND_END)
            {
                ushort id = inc.ReadUInt16();
                if (!acc.TryGetValue(id, out var a)) return;

                // Write the .ogg to a temp file.
                string dir = System.IO.Path.Combine(Plugin.ModDir, "ServerSpeech");
                System.IO.Directory.CreateDirectory(dir);
                string path = System.IO.Path.Combine(dir, $"{id}-{System.DateTime.UtcNow.Ticks}.ogg");
                System.IO.File.WriteAllBytes(path, a.Ms.ToArray());

                a.Ms.Dispose();
                acc.Remove(id);

                // Find the character it is meant for.
                if (Entity.FindEntityByID(id) is Character ch)
                {
                    // Play it on that character.
                    TTSHelper.PlayOggSpeech(ch, path, a.Radio, debug, true);
                }

                Utils.LogMessage($"[BOT-TTS][CL] END id={id} wrote={path}");
            }
        }
    }
}