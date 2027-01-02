// The About window of Windows. The app has no menu there.
#include <windows.h>

static wchar_t about_text[512];

void bloodlens_about_init(const char *text, size_t len) {
    int n = MultiByteToWideChar(CP_UTF8, 0, text, (int)len, about_text, 511);
    about_text[n] = 0;
}

void bloodlens_about_show(void) {
    // 1 is the icon that package.blood puts in the program.
    MSGBOXPARAMSW box = { .cbSize = sizeof box, .hwndOwner = GetActiveWindow(), .hInstance = GetModuleHandleW(NULL),
        .lpszText = about_text, .lpszCaption = L"About Bloodlens", .dwStyle = MB_OK | MB_USERICON, .lpszIcon = MAKEINTRESOURCEW(1) };
    MessageBoxIndirectW(&box);
}
