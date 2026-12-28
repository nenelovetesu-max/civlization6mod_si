# 宏山科学院 · 祀 | Hongshan Academy of Sciences — Si

[简体中文](#简体中文) · [English](#english)　|　`v0.6.32-fix106` · Mod 130

## 简体中文

**[在 Steam 创意工坊订阅](https://steamcommunity.com/sharedfiles/filedetails/?id=3855244859)** · [下载 GitHub 版 ZIP](https://github.com/nenelovetesu-max/1/archive/refs/heads/main.zip)

祀率领宏山科学院加入《文明 VI》。派墨魉赶在对手之前建成世界奇观，或让它在已经建成的奇观上「落款」，永久提高奇观的产出。

需要**《风云变幻》资料片**。模组支持简体中文和英文。

### 建成世界奇观时会获得什么？

祀带领宏山科学院建成一座世界奇观时，两项能力依次生效。

| 顺序 | 能力 | 完工奖励 |
| --- | --- | --- |
| 1 | 祀 · 山河为墨 | **免费完成 1 项科技和 1 项市政**。奇观每回合额外提供粮食、生产力、金币、科技值、文化值和信仰值各 1 点。 |
| 2 | 宏山科学院 · 壤流不息 | 从其余符合条件的项目中触发 **1 次尤里卡和 1 次鼓舞**。 |

免费项目优先从奇观所属时代选取。同一时代内，优先完成正在研究的项目，其次选择基础费用最低的项目。已经触发尤里卡或鼓舞的项目也能免费完成。通过占领城市获得的奇观不会触发这两组奖励。

### 特色玩法

- **奇观与城市**　建造世界奇观所需的生产力降低 20%，首座额外降低 50%。城市的粮食、生产力、科技值、文化值、金币和信仰值提高 20%，每多一种区域或奇观再提高 2%。区域及其正常运作的非奇观建筑提供双倍伟人点数。
- **墨魉**　研究「砌砖」后可训练。将墨魉移至奇观施工地块或相邻地块，每消耗 1 次建造次数，可投入相当于原始造价 5% 的生产力。选择「落款」会让墨魉隐退，一次用完剩余次数，每次投入 10%。溢出的次数可永久提高奇观产出。
- **缘缘庄**　解锁「封建主义」后即可建造，取代社区。山脉、奇观和河流都能增加住房。缘缘庄建成且未被掠夺时，城内每位市民每回合额外贡献 0.5 点全产出。
- **烟火生缘**　拥有缘缘庄的城市可开展此项目。完成后会尝试在空地上生成随机奢侈品，并把项目造价的 50% 存入共享伟人点数池。

### 安装与启用

以下方式任选其一。切换版本前，请先取消旧版订阅或把旧版文件夹移出 `Mods`。从 GitHub 下载需要仓库访问权限。

- **Steam 创意工坊（推荐）**　打开[模组页面](https://steamcommunity.com/sharedfiles/filedetails/?id=3855244859)，点击「订阅」，等待 Steam 下载完成。后续更新由 Steam 自动下载。
- **GitHub 手动安装（Windows）**　退出游戏，下载并解压 ZIP。只把其中的 `Hongshan Academy` 文件夹复制到「文档」下的 `My Games\Sid Meier's Civilization VI\Mods\` 目录。确认清单路径为 `Mods\Hongshan Academy\HongshanAcademy.modinfo`。

- **Git 命令行**　只需安装 Git，无需 GitHub CLI（`gh`）。在 `Mods` 目录外打开终端，首次下载时运行

  ```sh
  git clone https://github.com/nenelovetesu-max/1.git Hongshan-Si
  ```

  以后在同一位置运行以下命令更新下载的副本

  ```sh
  git -C Hongshan-Si pull --ff-only
  ```

  每次下载或更新后，退出游戏，将 `Hongshan-Si` 中的 `Hongshan Academy` 文件夹按上方手动安装步骤复制到 `Mods`。更新时先把旧版移出 `Mods`。

**启用模组**　启动游戏，在「附加内容 → 模组」中启用「宏山科学院 · 祀」。创建游戏时选择**《风云变幻》规则集**，然后选择领袖「祀」。如果找不到祀，请检查规则集和清单路径。

---

## English

**[Subscribe on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3855244859)** · [Download ZIP from GitHub](https://github.com/nenelovetesu-max/1/archive/refs/heads/main.zip)

Lead the Hongshan Academy of Sciences as Si in *Civilization VI*. Send a Moliang to finish a World Wonder before a rival does, or have it **Sign Off** on a completed wonder to increase its yields permanently.

Requires the **Gathering Storm** expansion. Available in English and Simplified Chinese.

### What happens when you complete a World Wonder?

When you build a World Wonder as Si leading the Hongshan Academy of Sciences, your leader and civilization abilities trigger in order.

| Order | Ability | Reward |
| --- | --- | --- |
| 1 | Si · Mountains and Rivers as Ink | **Complete 1 Technology and 1 Civic for free.** The wonder also gains +1 each to Food, Production, Gold, Science, Culture, and Faith per turn. |
| 2 | Hongshan Academy of Sciences · Unceasing Flow | **Trigger 1 Eureka and 1 Inspiration** for other eligible items. |

The game first looks for unfinished Technologies and Civics from the wonder’s era. Within that era, it favors your current research, then the item with the lowest base cost. Previously boosted items are still eligible for free completion. Capturing a city with a wonder grants neither completion reward.

### Unique features

- **Wonders and cities** — World Wonders cost 20% less Production, with an additional 50% discount for your first. Cities gain +20% Food, Production, Science, Culture, Gold, and Faith, plus another 2% for each distinct type of district or wonder in the city. Districts and their functioning non-wonder buildings generate double Great Person points.
- **Moliang** — Unlocked with Masonry. Move onto or next to a wonder under construction and spend a build charge to contribute 5% of its original Production cost. **Sign Off** retires the unit and spends all remaining charges at 10% each. Excess charges permanently increase the wonder’s yields.
- **Yuanyuan Manor** — Replaces the Neighborhood and unlocks with Feudalism. Adjacent Mountains, wonders, and rivers provide extra Housing. While the Manor is complete and unpillaged, each Citizen in the city provides +0.5 of each of the six standard yields per turn.
- **Fireworks of Fate** — Cities with a Yuanyuan Manor can run this project. On completion, it creates a random Luxury Resource if a suitable tile is available and adds half the project’s Production cost to a shared pool of Great Person points.

### Installation and setup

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

[返回中文](#简体中文) · [Back to English](#english)
