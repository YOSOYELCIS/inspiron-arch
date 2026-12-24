#include <X11/Xlib.h>
#include <X11/Xft/Xft.h>
#include <X11/keysym.h>
#include <X11/Xutil.h>
#include <stdio.h>
#include <string.h>

#define WIDTH 800
#define HEIGHT 500

typedef struct
{
    const char *shortcut;
    const char *description;
} Shortcut;

static const Shortcut shortcuts[] = {
    {"Super + Shift + C", "Close window"},
    {"Super + B", "Toggle status bar"},
    {"Super + J / K", "Switch focused window"},
    {"Super + M", "Monocle layout"},
    {"Super + T", "Tiled layout"},
    {"Super + F", "Floating layout"},
    {"Super + A", "Application launcher"},
    {"Super + Shift + Enter", "Open terminal"},
    {"Super + Shift + Q", "Exit dwm"}
};

void draw_text(XftDraw *draw, XftColor *color,
               XftFont *font, int x, int y,
               const char *text)
{
    XftDrawStringUtf8(
        draw, color, font, x, y,
        (const FcChar8 *)text,
        strlen(text)
    );
}

int main(void)
{
    Display *dpy = XOpenDisplay(NULL);

    if (!dpy)
        return 1;

    int screen = DefaultScreen(dpy);
    Window root = RootWindow(dpy, screen);

    Visual *visual = DefaultVisual(dpy, screen);
    Colormap cmap = DefaultColormap(dpy, screen);

    int x = (DisplayWidth(dpy, screen) - WIDTH) / 2;
    int y = (DisplayHeight(dpy, screen) - HEIGHT) / 2;

    XftColor green, white, blue;

    XftColorAllocName(dpy, visual, cmap,
                      "#89D185", &green);

    XftColorAllocName(dpy, visual, cmap,
                      "#F0F0F0", &white);

    XftColorAllocName(dpy, visual, cmap,
                      "#9CDCFE", &blue);

    Window win = XCreateSimpleWindow(
        dpy, root, x, y, WIDTH, HEIGHT,
        2, green.pixel, BlackPixel(dpy, screen)
    );

    XStoreName(dpy, win, "Inspiron Keybindings");

    XClassHint hint = {"keyhelp", "Keyhelp"};
    XSetClassHint(dpy, win, &hint);

    XSelectInput(dpy, win,
                 ExposureMask | KeyPressMask);

    Atom wm_delete = XInternAtom(
        dpy, "WM_DELETE_WINDOW", False
    );

    XSetWMProtocols(dpy, win, &wm_delete, 1);

    XMapRaised(dpy, win);

    XftFont *font = XftFontOpenName(
        dpy, screen, "monospace:size=12"
    );

    XftFont *title = XftFontOpenName(
        dpy, screen, "monospace:bold:size=18"
    );

    if (!font || !title)
    {
        XCloseDisplay(dpy);
        return 1;
    }

    XftDraw *draw = XftDrawCreate(
        dpy, win, visual, cmap
    );

    int running = 1;
    XEvent event;

    while (running)
    {
        XNextEvent(dpy, &event);

        if (event.type == Expose)
        {
            XClearWindow(dpy, win);

            draw_text(draw, &green, title,
                      25, 40, "INSPIRON | KEYBINDINGS");

            int row = 90;

            for (size_t i = 0;
                 i < sizeof(shortcuts) /
                     sizeof(shortcuts[0]); i++)
            {
                draw_text(draw, &blue, font,
                          25, row,
                          shortcuts[i].shortcut);

                draw_text(draw, &white, font,
                          350, row,
                          shortcuts[i].description);

                row += 35;
            }

            draw_text(draw, &green, font,
                      25, HEIGHT - 25,
                      "Press ESC to close");
        }
        else if (event.type == KeyPress)
        {
            if (XLookupKeysym(&event.xkey, 0)
                == XK_Escape)
                running = 0;
        }
        else if (event.type == ClientMessage)
        {
            if ((Atom)event.xclient.data.l[0]
                == wm_delete)
                running = 0;
        }
    }

    XftDrawDestroy(draw);
    XftFontClose(dpy, font);
    XftFontClose(dpy, title);

    XftColorFree(dpy, visual, cmap, &green);
    XftColorFree(dpy, visual, cmap, &white);
    XftColorFree(dpy, visual, cmap, &blue);

    XDestroyWindow(dpy, win);
    XCloseDisplay(dpy);

    return 0;
}