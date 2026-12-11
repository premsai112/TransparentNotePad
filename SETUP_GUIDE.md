# TransparentNotePad - Setup Guide

## ✅ What's Done
- ✅ Code written and tested
- ✅ GitHub repository created: https://github.com/premsai112/TransparentNotePad
- ✅ Xcode installed on your Mac
- ✅ All files ready

## 🚀 Final 5-Minute Setup

### Step 1: Open Xcode
- Press **Cmd+Space**
- Type: `Xcode`
- Press Enter

### Step 2: Create New Project
- In Xcode menu: **File → New → Project**
- Wait for template picker to appear

### Step 3: Select Template
- Click **macOS** tab (top)
- Select **App** (should be first option)
- Click **Next** (bottom right)

### Step 4: Configure Project
Fill in these fields:

| Field | Value |
|-------|-------|
| Product Name | `TransparentNotePad` |
| Team | (leave blank or select yours) |
| Organization | (your name) |
| Language | **Swift** ⭐ |
| Interface | **SwiftUI** ⭐ |

Then click **Next**

### Step 5: Choose Save Location
- Pick any location (Desktop or Documents recommended)
- Click **Create**

### Step 6: Wait for Xcode to Load
Xcode will create the new project - wait about 10 seconds

### Step 7: Delete Default File
In left sidebar, you'll see files:
1. **Right-click** `ContentView.swift`
2. Select **Delete**
3. Choose **Remove Reference**

### Step 8: Open App File
1. In left sidebar, click `TransparentNotePadApp.swift`
2. Click in the editor (right side)
3. Select all code: **Cmd+A**
4. Press **Delete** to clear it

### Step 9: Paste the Code
1. Copy this URL: 
   https://raw.githubusercontent.com/premsai112/TransparentNotePad/main/TransparentNotePad.swift

2. Open in browser and copy all text

3. Go back to Xcode

4. Paste with **Cmd+V**

### Step 10: Save
- Press **Cmd+S** to save

### Step 11: Build & Run
- Press **Cmd+R** or click the ▶️ play button (top left)
- Wait for build to complete (1-2 minutes)
- Your transparent notepad will launch! 🎉

---

## ✨ Success!

Once the app launches:
- Try creating a note (click +)
- Use **Cmd+Shift+N** to show/hide from anywhere
- Click ⚙️ for settings
- Adjust transparency slider
- Notes auto-save every 10 seconds

---

## 🆘 Troubleshooting

**"Build failed" error?**
- Check Product Name matches `TransparentNotePad`
- Make sure Language is Swift and UI is SwiftUI

**App won't launch?**
- Try building again: Cmd+R
- Check the build log at bottom of Xcode

**Can't find files in sidebar?**
- Click the folder icon at top left of sidebar
- Look for files under project name

---

**That's it! You've built your first macOS app!** 🎊
