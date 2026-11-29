<p align="center">
  <img src="https://github.com/Prayag2/kde_modernclock/blob/main/assets/logo.jpg" width=100/>
  <h2 align="center">Modern Clock for KDE</h2>
  <p align="center">A modern looking clock widget!</center>
</p>

<p align="center">
<a href="https://github.com/prayag2/kde_modernclock/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/prayag2/kde_modernclock?color=%233DAEE9&style=for-the-badge"></a>
<a href="https://github.com/prayag2/kde_modernclock/network"><img alt="GitHub forks" src="https://img.shields.io/github/forks/prayag2/kde_modernclock?color=%233DAEE9&style=for-the-badge"></a>
<a href="https://github.com/prayag2/kde_modernclock/issues"><img alt="GitHub issues" src="https://img.shields.io/github/issues/prayag2/kde_modernclock?color=%233DAEE9&style=for-the-badge"></a>
</p>

<p align="center">
  <img src="https://github.com/Prayag2/kde_modernclock/blob/main/assets/ss.png"/>
</p>

## This fork: flexible layout (Plasma 6)

Fork of [prayag2/kde_modernclock](https://github.com/prayag2/kde_modernclock) with a much more configurable layout:

- **Drag-and-drop layout editor** in the settings: drag Day, Date and Time onto up to three lines, or side by side on one line, in any order.
- **Live preview chips** that show the real day / date / time in the format, font and colour you picked.
- **Per-item font** (every installed font, previewed in its own typeface) and **bold**.
- **Vertical gap** between lines and **horizontal gap** between items, both can go negative, so the clock fits in a thin panel.
- Show/hide checkboxes drive the editor, and a date format like `dd MMM 'yy` prints an apostrophe instead of a literal "YY".

<p align="center">
  <img src="assets/panel.png"/>
  <img src="assets/settings.png" width="520"/>
</p>

Install this fork: `git clone https://github.com/slm020/kde_modernclock && kpackagetool6 -t Plasma/Applet -i kde_modernclock/package` (use `-u` to upgrade), then add "Modern Clock" as a widget. All credit for the original widget goes to Prayag Jain; this fork keeps the GPL licence.

## Installation
#### KDE Store (Preferred way)
1. Right click on the desktop
2. Click on "Add Widgets"
3. Click on "Get New Widgets"
4. Click on "Download New Plasma Widgets"
5. Search for "Modern Clock"
6. Click on "Install" and you're done!

#### From this repository
1. Clone this repository  
`git clone https://github.com/prayag2/kde_modernclock && cd kde_modernclock/`  
2. Install using the script  
`kpackagetool5 -i package`
