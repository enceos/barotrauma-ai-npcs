using Barotrauma;
using System;
using System.Collections.Generic;
using System.IO;
using Microsoft.Xna.Framework;

namespace AI_NPCs
{
    public static class Utils
    {
        public static string GetCharacterDirectory(string saveDirectory, Character character)
        {
            string identifier = character.Info.GetIdentifierUsingOriginalName().ToString();
            string originalName = character.Info.OriginalName;
            return Path.Combine(saveDirectory, $"{identifier} - {originalName}");
        }

        public static void LogMessage(string msg, bool debug = false, Color? color = null)
        {
            Color finalColor = color ?? Color.Green;
            if (debug) DebugConsole.NewMessage(msg, finalColor);
        }

        public static void LogError(string msg)
        {
            DebugConsole.NewMessage(msg, Color.Red);
        }

        public static string GetLanguageCode(string languageName)
        {   
            var languageCodes = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
            {
                { "Brazilian Portuguese", "pt" }, // Whisper treats all Portuguese as "pt".
                { "Castilian Spanish", "es" }, // Same code as Latin American Spanish.
                { "Latinamerican Spanish", "es" }, // Both map to "es".
                { "English", "en" },
                { "French", "fr" },
                { "German", "de" },
                { "Japanese", "ja" },
                { "Korean", "ko" },
                { "Polish", "pl" },
                { "Russian", "ru" },
                { "Simplified Chinese", "zh" },
                { "Traditional Chinese", "zh" }, // Whisper doesn't distinguish script.
                { "Turkish", "tr" },
                { "Finnish (Google Translate)", "fi" }
            };

            if (languageCodes.TryGetValue(languageName, out string code))
            {
                return code;
            }

            return "";
        }

        /// <summary>
        /// Decodes a base64-encoded PNG (or any binary) string and writes it to outputPath.
        /// Returns true on success; false with error message on failure.
        /// </summary>
        public static bool TryWriteBytesFromBase64(string b64, string outputPath)
        {
            if (string.IsNullOrWhiteSpace(b64))
            {
                return false;
            }

            if (string.IsNullOrWhiteSpace(outputPath))
            {
                return false;
            }

            byte[] bytes;
            try
            {
                bytes = Convert.FromBase64String(b64);
            }
            catch (FormatException)
            {
                return false;
            }

            try
            {
                var dir = Path.GetDirectoryName(outputPath);
                if (!string.IsNullOrEmpty(dir))
                {
                    Directory.CreateDirectory(dir);
                }

                File.WriteAllBytes(outputPath, bytes);
                return true;
            }
            catch (Exception ex)
            {
                return false;
            }
        }
    }
}