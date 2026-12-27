# Hongshan Academy of Sciences — Si

[Home](../README.md) · [简体中文](zh-CN.md) · English　·　`v0.6.32-fix103` · Mod 127

**[Subscribe on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3855244859)** · [Download ZIP from GitHub](https://github.com/nenelovetesu-max/1/archive/refs/heads/main.zip)

Lead the Hongshan Academy of Sciences as Si in *Civilization VI*. Send a Moliang to finish a World Wonder before a rival does, or have it **Sign Off** on a completed wonder to increase its yields permanently.

Requires the **Gathering Storm** expansion. Available in English and Simplified Chinese.

## What happens when you complete a World Wonder?

When you build a World Wonder as Si leading the Hongshan Academy of Sciences, your leader and civilization abilities trigger in order.

| Order | Ability | Reward |
| --- | --- | --- |
| 1 | Si · Mountains and Rivers as Ink | **Complete 1 Technology and 1 Civic for free.** The wonder also gains +1 each to Food, Production, Gold, Science, Culture, and Faith per turn. |
| 2 | Hongshan Academy of Sciences · Unceasing Flow | **Trigger 1 Eureka and 1 Inspiration** for other eligible items. |

The game first looks for unfinished Technologies and Civics from the wonder’s era. Within that era, it favors your current research, then the item with the lowest base cost. Previously boosted items are still eligible for free completion. Capturing a city with a wonder grants neither completion reward.

## Unique features

- **Wonders and cities** — World Wonders cost 20% less Production, with an additional 50% discount for your first. Cities gain +10% Food, Production, and Science, plus another 1% for each distinct type of district or wonder in the city. Districts and their functioning non-wonder buildings generate double Great Person points.
- **Moliang** — Unlocked with Masonry. Move onto or next to a wonder under construction and spend a build charge to contribute 5% of its original Production cost. **Sign Off** retires the unit and spends all remaining charges at 10% each. Excess charges permanently increase the wonder’s yields.
- **Yuanyuan Manor** — Replaces the Neighborhood and unlocks with Feudalism. Adjacent Mountains, wonders, and rivers provide extra Housing. While the Manor is complete and unpillaged, each Citizen in the city provides +0.5 of each of the six standard yields per turn.
- **Fireworks of Fate** — Cities with a Yuanyuan Manor can run this project. On completion, it creates a random Luxury Resource if a suitable tile is available and adds half the project’s Production cost to a shared pool of Great Person points.

## Installation and setup

Choose one installation method. Before switching, unsubscribe from the previous version or move its folder out of `Mods`. Both GitHub download methods require repository access.

- **Steam Workshop (recommended)** — Open the [Workshop page](https://steamcommunity.com/sharedfiles/filedetails/?id=3855244859), select **Subscribe**, and wait for Steam to finish downloading. Steam will download future updates automatically.
- **Manual installation from GitHub (Windows)** — Close the game, download the ZIP, and extract it. Copy only the `Hongshan Academy` folder into `Documents\My Games\Sid Meier's Civilization VI\Mods\`. Check that the manifest is at `Mods\Hongshan Academy\HongshanAcademy.modinfo`.

- **Git command line** — You only need Git. GitHub CLI (`gh`) is optional. Open a terminal outside `Mods` and run this command once.

  ```sh
  git clone https://github.com/nenelovetesu-max/1.git Hongshan-Si
  ```

  For future updates, run this command from the same location.

  ```sh
  git -C Hongshan-Si pull --ff-only
  ```

  After each download or update, close the game and copy the `Hongshan Academy` folder from `Hongshan-Si` into `Mods` as described above. Move any previous copy out of `Mods` first.

**Enable the mod** — Launch the game and enable **Hongshan Academy - Si** under **Additional Content → Mods**. When creating a game, select the **Gathering Storm** ruleset and choose **Si** as your leader. If Si is missing from the list, check the ruleset and the manifest path.

---

[Home](../README.md) · [简体中文](zh-CN.md) · English
