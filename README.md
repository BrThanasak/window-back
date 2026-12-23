# window-back

Cmd+Tab to a Mac app whose windows are closed or minimized, and its window comes back.

![Two desktops side by side. The Notes window is minimized, then Cmd+Tab switches back to Notes. Without window-back no window appears. With it, the window comes back.](images/demo.gif)

*Illustration, not a screen recording.*

A small background program: no window, no Dock icon, no menu bar icon, and no permissions to grant.

## Install

You need Apple's Command Line Tools (`xcode-select --install`). In this folder, run:

```sh
./install.sh
```

It builds the program, puts it in `~/.local/bin`, and starts it now and at every login.

To remove it:

```sh
./install.sh remove
```

## How it works

When you switch apps, window-back checks whether the new app has a window on screen. If not, it asks the app to reopen, like a click on its Dock icon.

## Good to know

- Apps that open no window when you click their Dock icon will not open one here either.
- It guesses Cmd+Tab from when you release the Command key, so it can sometimes guess wrong. In return, it never needs permission to read your keyboard.
- Finder is left alone. To leave out more apps, add their bundle ids to `excluded` in `window-back.swift` and run `./install.sh` again.
- Don't run it together with another app that does the same job.
- `~/Library/Logs/window-back.log` lists the apps it reopened. Nothing is sent anywhere.
- Tested on one Intel Mac with macOS 15. Not tested on Apple silicon.

## ภาษาไทย

กด Cmd+Tab ไปหาแอปที่ปิดหรือย่อหน้าต่างไว้ แล้วหน้าต่างจะกลับมาเอง โปรแกรมทำงานเบื้องหลัง ไม่มีไอคอน และไม่ต้องเปิดสิทธิ์ใด ๆ

ติดตั้งด้วย `./install.sh` และถอนด้วย `./install.sh remove`

## License

[MIT](LICENSE)
