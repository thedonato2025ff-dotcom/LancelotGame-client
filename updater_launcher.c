/*
 * LANCELOT GAMES - Lanzador del actualizador
 * Ejecuta Actualizador_Lancelot.ps1 de la carpeta donde vive este exe.
 * Compilar: gcc -O2 -s -o "Actualizar Lancelot.exe" updater_launcher.c -mwindows
 */
#include <windows.h>
#include <stdio.h>

int WINAPI WinMain(HINSTANCE hInst, HINSTANCE hPrev, LPSTR cmd, int show)
{
    char dir[MAX_PATH];
    char ps1[MAX_PATH];
    char cmdline[MAX_PATH * 2];
    STARTUPINFOA si;
    PROCESS_INFORMATION pi;
    DWORD len;

    len = GetModuleFileNameA(NULL, dir, MAX_PATH);
    if (len == 0 || len >= MAX_PATH) {
        MessageBoxA(NULL, "No se pudo obtener la ruta del programa.",
                    "Lancelot Games", MB_OK | MB_ICONERROR);
        return 1;
    }
    /* quitar el nombre del exe -> quedarse con la carpeta */
    while (len > 0 && dir[len - 1] != '\\' && dir[len - 1] != '/') len--;
    dir[len] = '\0';

    snprintf(ps1, sizeof(ps1), "%sActualizador_Lancelot.ps1", dir);

    if (GetFileAttributesA(ps1) == INVALID_FILE_ATTRIBUTES) {
        MessageBoxA(NULL,
            "No se encontro Actualizador_Lancelot.ps1\n"
            "junto a este programa.\n\n"
            "Volve a instalar el cliente Lancelot Games.",
            "Lancelot Games", MB_OK | MB_ICONERROR);
        return 1;
    }

    /* powershell -NoProfile -ExecutionPolicy Bypass -File "ps1" -Root "dir" */
    snprintf(cmdline, sizeof(cmdline),
        "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"%s\" -Root \"%s\"",
        ps1, dir);

    ZeroMemory(&si, sizeof(si));
    si.cb = sizeof(si);
    ZeroMemory(&pi, sizeof(pi));

    if (!CreateProcessA(NULL, cmdline, NULL, NULL, FALSE, 0, NULL, dir, &si, &pi)) {
        MessageBoxA(NULL, "No se pudo iniciar PowerShell.", "Lancelot Games",
                    MB_OK | MB_ICONERROR);
        return 1;
    }
    WaitForSingleObject(pi.hProcess, INFINITE);
    CloseHandle(pi.hThread);
    CloseHandle(pi.hProcess);
    return 0;
}
