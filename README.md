# DESD
deftease’s-survival-datapack-for-minecraft
# DESD v4.0.1

DeftEase's Survival Datapack · Minecraft Java 1.21.8 · 数据包格式 81

本版只依赖 Carpet 主模组，无需其他模组、Carpet 附属模组或额外资源包。保留 v2.2.2、v3.0.0、v3.1.0 和 v4.0.0 的全部 7,011 个统计编号、目标、计分条件和公开函数。编号、目标名和含义一一对应。正常升级无需清理、恢复或重算。总建造数恢复方式不变，普通玩家切榜保持无冷却。

运行包与维护工程分开。runtime 内只有游戏 ZIP 和 desd_score.sc，两者需配套安装。development 内为独立源码、注册表、导入工具和测试。备份不会打入运行包。

普通分类按英文注册名排列，显示语言不影响顺序。总计及常用统计保留固定顺序。上一项、下一项和三种顺序轮播按有效编号前进。随机分类从所有有效编号中等概率抽取，跳过当前项，包括零分项。

## 安装和升级

如果拿到完整发行目录，Windows 用户可在保存并退出世界后，从发行目录打开 PowerShell 运行 .\Install.ps1。默认目标是发行目录上一级下的 .minecraft\versions\1.21.8\saves\survival。也可添加 -WorldPath '完整世界路径'。安装程序会校验新文件，将适用于该 Minecraft 版本的 DESD 旧版数据包和旧脚本移到发行目录下的 backups，再安装新版 ZIP 和脚本。-BackupOnly 仅复制旧文件。它不改动 level.dat、记分板或玩家数据。

手动安装步骤如下。

1. 关闭世界，在世界目录外备份旧 ZIP 和 scripts/desd_score.sc。建议先在世界副本中验收。
2. 在世界的 datapacks 目录中只启用一个 DESD 生存统计包，将旧包移到世界外，放入本版 runtime/DESDv4.0.1_ForMC1.21.8.zip。其他功能包可以保留。
3. 把本版 runtime/desd_score.sc 放入世界的 scripts 目录，替换旧文件。游戏 ZIP 内不再重复存放脚本。
4. 打开世界，用 /datapack list enabled 确认新包已启用。如脚本未自动加载，运行 /script load desd_score。若旧版脚本仍在运行，先 /script unload desd_score，再加载新版。
5. 确认 /desd_score help 显示 4.0.1，用 /trigger desd.menu set 93 核对轮播状态。首次启动会核对退出次数的 ALL，不会批量恢复玩家分数。

已执行过深度清理的存档会按新安装初始化。已被清除的旧分数不会自动恢复。

需要回退时，关闭世界，将新版 ZIP 移到世界外，并把备份中的 datapacks 和 scripts 文件按原名放回。不要执行 /function desd:uninstall 来升级，它会移除统计目标和分数。

## 玩家入口

- /trigger desd.menu set 1 打开个人菜单。11 为常用统计，90 为其他选项，93 为轮播设置。
- /trigger desd.stats set 4 切换全服侧边栏到总挖掘数。输入其他有效编号即可切换。
- /trigger desd.next set 1 在全部有效编号间前进一项，不受自动轮播分类限制。手动切换会重置轮播计时。

| 分类 | 有效编号 | 数量 |
| --- | --- | ---: |
| 总计 | 0–4 | 5 |
| 通用 | 100–175 | 76 |
| 生物击杀 | 1000–1083 | 84 |
| 被生物击杀 | 2000–2083 | 84 |
| 挖掘 | 10000–11101 | 1,102 |
| 使用 | 20000–21414 | 1,415 |
| 合成 | 30000–31414 | 1,415 |
| 拾起 | 40000–41414 | 1,415 |
| 丢弃 | 50000–51414 | 1,415 |

## 榜单标题的语言

Carpet 从玩家上报的客户端语言选择标题。进入世界时会检查一次，此后每 20 个游戏刻检查一次。修改语言后返回世界继续游戏，正常速度下约一秒内生效。单人暂停时计时会暂停。无需切换按钮、重载世界或重算统计。切换语言只更新当前榜单的标题，不改变轮播计时，也不会重新打开手动隐藏的侧栏。

| 编号 | 简体中文 | 英文 |
| --- | --- | --- |
| 0 | 总建造数 | Total Blocks Placed |
| 1 | 总合成数 | Total Items Crafted |
| 2 | 总拾起数 | Total Items Picked Up |
| 3 | 总丢弃数 | Total Items Dropped |
| 4 | 总挖掘数 | Total Blocks Mined |
| 1080 | 僵尸击杀数 | Zombie Kills |
| 2080 | 被僵尸击杀次数 | Deaths to Zombies |
| 11067 | 白色旗帜挖掘次数 | White Banners Mined |
| 11080 | 白色旗帜（墙上）挖掘次数 | White Wall Banners Mined |
| 20411 | 钻石镐使用次数 | Diamond Pickaxe Uses |

- 单人游戏跟随本人，开放局域网时共享侧栏的自定义标题跟随房主。专用服务器的共享自定义标题默认使用简体中文。76 个通用统计沿用原版翻译键，由各客户端显示。假人不参与语言选择。
- 统计菜单、常用统计和切榜公告中的榜单名称按每位接收者的语言生成。已发出的聊天内容保留发送时的文字，重新打开菜单即可看到新语言。主菜单、翻页、轮播控制和管理帮助仍使用中文。
- 重点维护简体中文和英文。其他语言的物品、方块、生物和可用分类优先采用原版翻译，缺少对应表达的总榜、击杀关系和墙旗标识使用英文。无需下载语言资源包。
- 可用 /trigger desd.stats set 20411 查看钻石镐使用次数，用 /trigger desd.menu set 11 核对常用统计。若一分钟内轮播会自动切榜，可在当前显示的任意榜单上观察语言变化。

## 轮播和维护

在主菜单进入「其他 → 轮播设置」，或使用 /trigger desd.menu set 93。轮播和侧栏全服共享，操作回执仅发送给操作者。页面显示打开时的状态，重新打开可刷新。先选范围，再点击「开启轮播」。选择间隔或范围会重置计时，保留原开关状态。多人同时修改时以最后执行的有效设置为准。

| 操作 | 玩家命令 | 管理员兼容入口 |
| --- | --- | --- |
| 开启 | /trigger desd.menu set 101 | /function desd:carousel/on |
| 关闭 | /trigger desd.menu set 102 | /function desd:carousel/off |
| 5、10、15、30、60 秒 | /trigger desd.menu set 205、210、215、230、260，任选一个编号 | /function desd:carousel/interval_10s 等 |
| 通用分类 | /trigger desd.menu set 302 | /function desd:carousel/scope_core_general |
| 常见分类 | /trigger desd.menu set 301 | /function desd:carousel/scope_common |
| 全部分类 | /trigger desd.menu set 300 | /function desd:carousel/scope_all_current |
| 随机分类 | /trigger desd.menu set 303 | /function desd:carousel/scope_random |

随机分类从全部 7,011 个现有记分项中抽取，包含零分榜。每次排除当前一项，其余记分项机会相同。允许隔次重复。全部分类按原编号顺序循环。常见分类包括总计、通用、击杀、挖掘和使用。通用分类包括总计和通用统计。手动切榜后仍沿用当前轮播设置，满一个间隔再切换。

首次初始化默认为关闭、全部分类、10 秒（200 游戏刻）。重载保留有效的开关、当前编号、间隔、进度和范围。普通玩家仅能通过固定操作调整轮播。清理、卸载和数据恢复仍受原有管理权限限制。

首次安装、目标数量或定义变更时重新注册目标及初始标题。由 v4.0.0 升级且目标完整时跳过全量注册。正常重载检查版本标记和目标数量，配套脚本在加载后核对一次目标名称。切榜和语言变化时会覆盖相应榜单手动设置的自定义标题。管理员修复缺失目标时可执行 /function desd:repair。该操作不恢复已删除的分数，也不修改现有目标的计分条件。

- /function desd:clear 临时隐藏侧边栏，下次显示或重载会恢复。
- /function desd:cleanup/runtime 重置运行状态。/function desd:cleanup/scoreholders 清除分数并关闭轮播，保留间隔和范围。/function desd:cleanup/desd_all 删除包括配置在内的所有 DESD 计分目标。清分操作不可撤销。

## 统计口径与脚本

放置事件通过进度统计，排除水、熔岩和细雪。脚本负责其余四个总榜和分榜 ALL。实时挖掘只计生存和冒险。ALL 汇总正分，跳过 ALL 本身及以 # 开头的内部持分者。切榜时保留 ALL，移除普通非正分项。

- 游戏时长、潜行时间、自上次死亡、自上次入眠、世界打开时间仍每 20 tick 同步。玩家退出后下一个可执行的 tick 校正编号 146。同一 tick 多人退出合并处理，脚本启动后补算一次。
- /desd_score recalculate all 146 按现有分数重算 146 的 ALL。省略 146 时对所有榜单重算。/desd_score recalculate 146 只清理非正分。
- /desd_score restore online、/desd_score restore player <玩家名>、/desd_score restore whitelist 均可追加编号或目标名。省略时按原版历史记录覆盖全部分数，包括按方块同名物品使用次数估算的总建造数。历史数据无法区分游戏模式，也无法精确重建实际放置记录。
- /desd_score reset <持分者> [编号] 会重置指定榜单或该持分者的全部 DESD 分数，并刷新 ALL。省略编号会清空该持分者的全部统计，请谨慎操作。
- /desd_score set <玩家名> <编号> <分数> 写入指定分数并重算该榜。
- 离线队列使用 Carpet 自带的假人命令，默认按玩家原名召唤。若当前环境另有假人前缀规则，仅在发出召唤命令期间临时关闭前缀，随后还原原值。发出召唤命令后等待 80 tick，按玩家名、假人类型和实体 ID 确认归属。未能确认时跳过，不进行自动重试。重复提交会保留第一项请求。
- /desd_score queue 查看进度。/desd_score queue clear 取消未完成的写入，已发出的任务仍在原回调时清理对应假人。请等待清理完成再卸载脚本。/desd_score fake_prefix_off 仅在存在前缀规则时生效，自动恢复无需执行。

## 离线导入工具

development/tools/desd_import_generator.py 使用同目录下的 desd_stats_index_1.21.8.json，校验所选运行 ZIP 的目标定义后读取 7,006 项分榜映射。也支持 v2.2.2、v3.0.0 和 v3.1.0 的内置索引。五个总榜不在此工具的导入范围。该工具不直接修改记分板。

在 development/tools 目录先运行 python desd_import_generator.py --world <世界目录> --datapack <数据包路径> --dry-run 查看摘要。确认后去掉 --dry-run，追加 --output <输出文件路径>。生成文件需要放在启用的数据包内 data/desd/function/import_existing_stats.mcfunction 处，再执行 /reload、/function desd:import_existing_stats 和 /desd_score recalculate all。默认跳过零分和无法对应玩家名的 UUID。大规模导入要留意世界命令链长度上限。
