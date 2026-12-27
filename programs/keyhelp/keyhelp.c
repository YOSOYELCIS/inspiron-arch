#include <X11/Xlib.h>
#include <X11/Xft/Xft.h>
#include <X11/keysym.h>
#include <X11/Xutil.h>
#include <stdio.h>
#include <string.h>

#define COUNT(a) (sizeof(a) / sizeof((a)[0]))
#define MAX(a, b) ((a) > (b) ? (a) : (b))

#define ROW_HEIGHT 24
#define WIDTH 1200

#define HEIGHT (110 + ROW_HEIGHT * MAX(COUNT(left_column), COUNT(right_column)))

typedef struct
{
    const char *shortcut;
    const char *description;
} Shortcut;

static const Shortcut left_column[] = {
    {"APPLICATIONS", NULL},
    {"Super + A", "Application menu"},
    {"Super + P", "Dmenu"},
    {"Super + Shift + Enter", "Terminal"},
    {"Super + V", "VS Code"},
    {"Super + W", "Firefox"},
    {"Super + E", "File manager"},
    {"Super + Shift + E", "Text editor"},
    {"Super + Shift + Tab", "Window search"},
    {"Super + .", "Emoji picker"},

    {"WORKSPACES", NULL},
    {"Super + 1-9", "Switch workspace"},
    {"Super + Shift + 1-9", "Move window"},
    {"Super + Ctrl + 1-9", "Toggle workspace"},
    {"Super + Ctrl + Shift + 1-9", "Toggle window tag"},
    {"Super + 0", "View all workspaces"},
    {"Super + Shift + 0", "Assign all tags"},
    {"Super + Tab", "Previous workspace"},

    {"AUDIO & DEVICES", NULL},
    {"Super + Up", "Increase volume"},
    {"Super + Down", "Decrease volume"},
    {"Super + Shift + M", "Toggle mute"},
    {"Super + Shift + A", "Audio mixer"},
    {"Super + Shift + B", "Bluetooth manager"}
};

static const Shortcut right_column[] = {
    {"WINDOW MANAGEMENT", NULL},
    {"Super + Shift + C", "Close window"},
    {"Super + J / K", "Switch focus"},
    {"Super + Ctrl + H / L", "Resize master"},
    {"Super + I / D", "Change master count"},
    {"Super + Enter", "Promote to master"},
    {"Super + M", "Monocle layout"},
    {"Super + T", "Tiled layout"},
    {"Super + F", "Floating layout"},
    {"Super + Space", "Toggle layout"},
    {"Super + Shift + Space", "Toggle floating"},
    {"Super + Control + , / .", "Focus monitor"},
    {"Super + Shift + , / .", "Move to monitor"},

    {"WINDOW GAPS", NULL},
    {"Super + Shift + =", "Increase gaps"},
    {"Super + Shift + -", "Decrease gaps"},
    {"Super + Shift + G", "Toggle gaps"},
    {"Super + Ctrl + G", "Reset gaps"},

    {"SYSTEM", NULL},
    {"Super + B", "Toggle status bar"},
    {"Print Screen", "Screenshot"},
    {"Super + F1", "Shortcut viewer"},
    {"Super + Shift + Q", "Exit dwm"},
    {"Super + Shift + P", "Power menu"},
    {"Ctrl + Shift + Esc", "Task manager"},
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

void draw_column(XftDraw *draw,
                 XftColor *green,
                 XftColor *blue,
                 XftColor *white,
                 XftFont *font,
                 const Shortcut *items,
                 size_t count,
                 int x, int y)
{
    for (size_t i = 0; i < count; i++)
    {
        if (items[i].description == NULL)
        {
            draw_text(draw, green, font,
                      x, y, items[i].shortcut);
        }
        else
        {
            draw_text(draw, blue, font,
                      x, y, items[i].shortcut);

            draw_text(draw, white, font,
                      x + 310, y,
                      items[i].description);
        }

        y += ROW_HEIGHT;
    }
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
        dpy, screen, "monospace:size=11"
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
            if (event.xexpose.count != 0) continue;

            XClearWindow(dpy, win);

            draw_text(draw, &green, title, 25, 40, "INSPIRON | KEYBINDINGS");

            draw_column(draw, &green, &blue, &white, font, left_column, COUNT(left_column), 25, 80);

            draw_column(draw, &green, &blue, &white, font, right_column, COUNT(right_column), WIDTH / 2 + 15, 80);

            draw_text(draw, &green, font, 25, HEIGHT - 20, "Press ESC to close");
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