using Barotrauma;
using System;
using System.Linq;
using System.Reflection;
using System.Threading;
using Microsoft.Xna.Framework;

namespace AI_NPCs
{
    public static class ReflectionProcessRunner
    {
        private static readonly Type? ProcessType =
            AppDomain.CurrentDomain.GetAssemblies().SelectMany(SafeTypes)
            .FirstOrDefault(t => t.FullName == "System.Diagnostics.Process");

        private static readonly Type? PsiType =
            AppDomain.CurrentDomain.GetAssemblies().SelectMany(SafeTypes)
            .FirstOrDefault(t => t.FullName == "System.Diagnostics.ProcessStartInfo");

        public static void StartProcess(bool debug, string exePath, string arguments, Action? onExit = null, Action<string>? onOutput = null, Action<string>? onError = null, Action<object>? storeProcess = null)
        {
            try
            {
                var assemblies = AppDomain.CurrentDomain.GetAssemblies();

                //var ProcessType = assemblies.SelectMany(a => SafeTypes(a)).FirstOrDefault(t => t.FullName == "System.Diagnostics.Process");
                //var PsiType = assemblies.SelectMany(a => SafeTypes(a)).FirstOrDefault(t => t.FullName == "System.Diagnostics.ProcessStartInfo");

                if (ProcessType == null || PsiType == null)
                {
                    DebugConsole.NewMessage("[ReflectionProcessRunner] Failed to find required types.", Color.Red);
                    return;
                }

                var psi = Activator.CreateInstance(PsiType);
                PsiType.GetProperty("FileName")?.SetValue(psi, exePath);
                PsiType.GetProperty("Arguments")?.SetValue(psi, arguments);
                PsiType.GetProperty("UseShellExecute")?.SetValue(psi, false);
                PsiType.GetProperty("RedirectStandardOutput")?.SetValue(psi, true);
                PsiType.GetProperty("RedirectStandardError")?.SetValue(psi, true);
                PsiType.GetProperty("RedirectStandardInput")?.SetValue(psi, true); // <-- required for 'q'
                PsiType.GetProperty("CreateNoWindow")?.SetValue(psi, true);

                var process = Activator.CreateInstance(ProcessType);

                // Store it if a handler is provided
                storeProcess?.Invoke(process);

                ProcessType.GetProperty("StartInfo")?.SetValue(process, psi);
                ProcessType.GetProperty("EnableRaisingEvents")?.SetValue(process, true);

                if (onExit != null)
                {
                    EventInfo? exitEvent = ProcessType.GetEvent("Exited");
                    if (exitEvent != null)
                    {
                        if (debug) DebugConsole.NewMessage("[ReflectionProcessRunner] Attached Exited event", Color.Gray);
                        EventHandler handler = (s, e) => onExit();
                        exitEvent.AddEventHandler(process, handler);
                    }
                }

                if (onOutput != null)
                {
                    EventInfo? outputEvent = ProcessType.GetEvent("OutputDataReceived");
                    if (outputEvent != null)
                    {
                        if (debug) DebugConsole.NewMessage("[ReflectionProcessRunner] Attached OutputDataReceived event", Color.Gray);
                        var handlerType = outputEvent.EventHandlerType;
                        var method = typeof(ReflectionProcessRunner).GetMethod(nameof(HandleOutput), BindingFlags.Static | BindingFlags.NonPublic);
                        Delegate handler = Delegate.CreateDelegate(handlerType, method);
                        outputEvent.AddEventHandler(process, handler);
                        _outputCallback = onOutput;
                    }
                }

                if (onError != null)
                {
                    EventInfo? errorEvent = ProcessType.GetEvent("ErrorDataReceived");
                    if (errorEvent != null)
                    {
                        if (debug) DebugConsole.NewMessage("[ReflectionProcessRunner] Attached ErrorDataReceived event", Color.Gray);
                        var handlerType = errorEvent.EventHandlerType;
                        var method = typeof(ReflectionProcessRunner).GetMethod(nameof(HandleError), BindingFlags.Static | BindingFlags.NonPublic);
                        Delegate handler = Delegate.CreateDelegate(handlerType, method);
                        errorEvent.AddEventHandler(process, handler);
                        _errorCallback = onError;
                    }
                }

                if (debug) DebugConsole.NewMessage("[ReflectionProcessRunner] Starting process", Color.Gray);
                ProcessType.GetMethod("Start", Type.EmptyTypes)?.Invoke(process, null);
                ProcessType.GetMethod("BeginOutputReadLine", Type.EmptyTypes)?.Invoke(process, null);
                ProcessType.GetMethod("BeginErrorReadLine", Type.EmptyTypes)?.Invoke(process, null);
            }
            catch (Exception ex)
            {
                DebugConsole.NewMessage("[ReflectionProcessRunner] Exception: " + ex.Message, Color.Red);
            }
        }

        private static void HandleOutput(object sender, object e)
        {
            string? data = e.GetType().GetProperty("Data")?.GetValue(e) as string;
            if (!string.IsNullOrEmpty(data)) _outputCallback?.Invoke(data);
        }

        private static void HandleError(object sender, object e)
        {
            string? data = e.GetType().GetProperty("Data")?.GetValue(e) as string;
            if (!string.IsNullOrEmpty(data)) _errorCallback?.Invoke(data);
        }

        private static Action<string>? _outputCallback;
        private static Action<string>? _errorCallback;

        private static Type[] SafeTypes(Assembly asm)
        {
            try { return asm.GetTypes(); } catch { return Array.Empty<Type>(); }
        }

        /*public static int StartProcessWithPid(bool debug, string exePath, string arguments, out object processObj, Action<string>? onOutput = null, Action<string>? onError = null)
        {
            processObj = null;

            try
            {
                var assemblies = AppDomain.CurrentDomain.GetAssemblies();
                //var ProcessType = assemblies.SelectMany(a => SafeTypes(a)).FirstOrDefault(t => t.FullName == "System.Diagnostics.Process");
                //var PsiType = assemblies.SelectMany(a => SafeTypes(a)).FirstOrDefault(t => t.FullName == "System.Diagnostics.ProcessStartInfo");

                if (ProcessType == null || PsiType == null)
                {
                    DebugConsole.NewMessage("[ReflectionProcessRunner] Failed to find required types.", Color.Red);
                    return -1;
                }

                var psi = Activator.CreateInstance(PsiType);
                PsiType.GetProperty("FileName")?.SetValue(psi, exePath);
                PsiType.GetProperty("Arguments")?.SetValue(psi, arguments);
                PsiType.GetProperty("UseShellExecute")?.SetValue(psi, false);
                PsiType.GetProperty("RedirectStandardOutput")?.SetValue(psi, true);
                PsiType.GetProperty("RedirectStandardError")?.SetValue(psi, true);
                PsiType.GetProperty("RedirectStandardInput")?.SetValue(psi, true);
                PsiType.GetProperty("CreateNoWindow")?.SetValue(psi, true);

                var process = Activator.CreateInstance(ProcessType);
                ProcessType.GetProperty("StartInfo")?.SetValue(process, psi);
                ProcessType.GetProperty("EnableRaisingEvents")?.SetValue(process, true);

                ProcessType.GetMethod("Start", Type.EmptyTypes)?.Invoke(process, null);
                ProcessType.GetMethod("BeginOutputReadLine", Type.EmptyTypes)?.Invoke(process, null);
                ProcessType.GetMethod("BeginErrorReadLine", Type.EmptyTypes)?.Invoke(process, null);

                if (onOutput != null)
                {
                    var handlerType = ProcessType.GetEvent("OutputDataReceived")?.EventHandlerType;
                    var method = typeof(ReflectionProcessRunner).GetMethod(nameof(HandleOutput), BindingFlags.Static | BindingFlags.NonPublic);
                    if (handlerType != null && method != null)
                    {
                        var handler = Delegate.CreateDelegate(handlerType, method);
                        ProcessType.GetEvent("OutputDataReceived")?.AddEventHandler(process, handler);
                        _outputCallback = onOutput;
                    }
                }

                if (onError != null)
                {
                    var handlerType = ProcessType.GetEvent("ErrorDataReceived")?.EventHandlerType;
                    var method = typeof(ReflectionProcessRunner).GetMethod(nameof(HandleError), BindingFlags.Static | BindingFlags.NonPublic);
                    if (handlerType != null && method != null)
                    {
                        var handler = Delegate.CreateDelegate(handlerType, method);
                        ProcessType.GetEvent("ErrorDataReceived")?.AddEventHandler(process, handler);
                        _errorCallback = onError;
                    }
                }

                processObj = process;
                return (int)ProcessType.GetProperty("Id")?.GetValue(process);
            }
            catch (Exception ex)
            {
                DebugConsole.NewMessage("[ReflectionProcessRunner] Exception: " + ex.Message, Color.Red);
                return -1;
            }
        }

        public static void StopProcessWithQ(object process)
        {
            try
            {
                var ProcessType = process.GetType();
                var stdin = ProcessType.GetProperty("StandardInput")?.GetValue(process);
                var writeMethod = stdin?.GetType().GetMethod("WriteLine", new[] { typeof(string) });
                writeMethod?.Invoke(stdin, new object[] { "q" });
            }
            catch (Exception ex)
            {   
                DebugConsole.NewMessage("[ReflectionProcessRunner] Failed to send 'q' to process: " + ex.Message, Color.Red);
            }
        }*/
    }
}