# MoonBit 十二月赛 · 提交材料草稿

> 这份文件只是草稿，**没有**以 jane 的名义注册、报名、提交、
> 创建 GitHub 仓库或加入群聊。等 jane 确认后，她自己按下面
> 步骤走。不要把这份文件里的任何内容当成已提交的证明。

## 1. 项目一句话介绍

用 MoonBit 实现的经典 CAN 帧解析与 UDS 请求/响应解析小工具库，
面向正在学 CAN、UDS 与嵌入式的学生：能校验 11/29 位 CAN ID、
构造与解析 UDS 常用服务（0x10、0x22、0x3E 等）、解析正/负响应
与 NRC，15 个测试全部通过，附可运行演示。

英文版（报名表如需英文）：

> A small MoonBit library for classic CAN frame parsing and UDS
> (ISO 14229-1) request/response parsing: it validates 11-bit and
> 29-bit CAN IDs, builds and parses common UDS services (0x10, 0x22,
> 0x3E, …), parses positive/negative responses and NRCs, ships with
> 15 passing tests and a runnable demo.

## 2. 功能清单

- [x] 经典 CAN：标准 ID 0–0x7FF、扩展 ID 0–0x1FFFFFFF 校验
- [x] CAN 数据帧 / 远程帧（RTR），DLC 0–8，每字节 0–255 校验
- [x] 演示线格式编码 / 解码往返（文档已注明不是 ISO 11898 位级格式）
- [x] UDS 服务名、NRC 名、正响应字节（请求 + 0x40）
- [x] UDS 正/负响应解析，`parse_read_data_response` 只取 DID 后数据
- [x] 请求构造：诊断会话 0x10、TesterPresent 0x3E、
      ReadDataByIdentifier 0x22、ECUReset 0x11
- [x] 黑盒测试 11 个 + 白盒测试 4 个，共 15 个，全部通过
- [x] 演示入口 `moon run cmd/main`，可复现
- [x] README、AI 使用说明、Apache-2.0 许可证

## 3. 报名表单要填的字段草稿

| 字段 | 草稿值 |
| --- | --- |
| 参赛者 GitHub ID | `17848657412jx`（jane 截图确认，2026-12-24） |
| 项目名 | `moonbit-can-tool` |
| 仓库地址（待 jane 创建后填） | `https://github.com/17848657412jx/moonbit-can-tool` |
| 模块名（moon.mod） | `17848657412jx/moonbit-can-tool` |
| 项目说明 | 见上面“一句话介绍” |
| 推荐人 GitHub ID | （没有就不填，不要编） |
| 参赛形式 | 个人独立参赛 |
| 方向 | 工具库（协议库） |

仓库地址现在还是占位：本地项目在
`~/workspace/moonbit-can-tool/`，**还没有**推到 GitHub，
jane 创建公开仓库后把这个目录推上去，地址才是真的。

## 4. jane 还需要自己做的步骤清单

1. **GitHub 账号**：确认账号就是 `17848657412jx`，能登录。
   不要把密码、验证码发给任何人，包括发给我。
2. **创建公开仓库**：在 GitHub 上新建公开仓库
   `moonbit-can-tool`（归属 `17848657412jx`），不要设成私有，
   否则赛事方看不到提交记录。
3. **推代码**：把本地 `~/workspace/moonbit-can-tool/` 推到
   那个仓库，保留连续、可追踪的提交记录。不要一次只推一个
   大 commit，最好按“库 → 测试 → 演示 → 文档”分几次推，
   这样初审能看到开发过程。
4. **飞书报名**：打开官方页面
   `https://moonbitlang.github.io/Hackathon2026/` 上的
   「项目申报」飞书表单，提交参赛信息、公开仓库地址和项目说明，
   字段按上面第 3 节填。
5. **加入赛事交流群**：按官网指引加群，群昵称改为自己的
   GitHub ID `17848657412jx`，否则会影响奖金发放。
6. **注册 MoonBit365**：报名后尽快用飞书报名时填写的
   GitHub 账号注册并登录 MoonBit365
   （`seekmoon.moonbitlang.com`），初审通过后第二天才会发
   价值 300 元的 Token，注册晚了可能领不到。
7. **自己跑一遍验证**：在自己的电脑上装 MoonBit 工具链，
   跑 `moon test` 和 `moon run cmd/main`，确认能通过，
   并能向评委解释技术选择（见 README 的 AI 使用说明）。
8. **等初审 / 验收**：初审是滚动审核，未通过可以修改后
   再提交；十二月赛报名与验收截止时间以官方通知为准，
   以官网为准，不要只信这份草稿。

## 5. 本地验证记录（2026-12-24，UTC 12:3x）

- 工具链：`moon 0.1.20261218 (6ec65ea 2026-12-18)`
- 安装问题：官方安装脚本解压时 tar 因 chown 权限报错，
  `~/.moon/bin/moon` 一开始没有可执行权限，
  用 `chmod -R u+x ~/.moon/bin/*` 修复；标准库 core 包
  也没有解出来，另行下载
  `https://cli.moonbitlang.com/cores/core-latest.tar.gz`，
  用 `tar --no-same-owner` 解到 `~/.moon/lib/core` 后才正常。
  这两个都是本机安装的 workaround，已如实记录。
- 验证结果：
  - `moon test`：Total tests: 15, passed: 15, failed: 0.
  - `moon run cmd/main`：正常跑完，输出见 README，
    包括 0x7DF 帧、UDS 0x22 读 VIN、VIN 数据 `[87, 65, 85]`。
  - `moon check` / `moon fmt` / `moon info`：通过，
    只有 1 条与 `println(Array[Int])` 有关的弃用警告，
    不影响运行与测试。
- 没有编造通过结果；没有替 jane 注册、报名、提交或建仓库。
