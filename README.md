# moonbit-can-tool

一个用 MoonBit 实现的经典 CAN（ISO 11898-1）帧解析与 UDS（ISO 14229-1）
请求 / 响应解析小工具库。面向正在学 CAN、UDS、RTOS 与嵌入式的学生，
边界很小、能跑、能测，不堆功能。

MoonBit 线上开源黑客松 2026–2027 · 十二月赛参赛项目。
参赛者 GitHub ID：`17848657412jx`
建议仓库：`https://github.com/17848657412jx/moonbit-can-tool`

## 能做什么

- 经典 CAN：11 位标准 ID（0–0x7FF）与 29 位扩展 ID（0–0x1FFFFFFF）
  校验、数据帧 / 远程帧（RTR）构造、DLC 0–8 校验、每字节 0–255 校验。
- 编码 / 解码往返：`encode_can_frame` / `decode_can_frame` 用一个
  简单演示线格式（4 字节大端 ID + 1 字节 DLC + 数据），**不是**
  ISO 11898 的位级帧格式，文档里已写明，只用于可测试的往返。
- UDS：服务名查询（0x10、0x11、0x22、0x27、0x2E、0x31、0x3E 等）、
  正响应服务字节（请求 + 0x40）、正 / 负响应解析（0x7F）、
  NRC（否定响应码）名查询、常用请求构造：
  `build_diagnostic_session`、`build_tester_present`、
  `build_read_data_by_identifier`（如 DID 0xF190 VIN）、`build_ecu_reset`，
  以及 `parse_read_data_response`（只取 DID 后面的数据）。

## 不能做什么（诚实说明）

- 不是 CAN FD：DLC 超过 8 会被拒绝。
- 不直接读写真实 CAN 总线 / 硬件，没有 socketCAN、串口或 USB-CAN 代码。
  它解析的是你已经拿到内存里的帧字节，适合学习、做上位机解析、
  写单元测试、给 RTOS / 嵌入式项目做协议层参考。
- 演示线格式不是真实 CAN 总线格式，不要把它当成总线抓包格式用。

## 怎么运行

需要 MoonBit 工具链（本项目在 `moon 0.1.20261218` 上验证通过）：

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash
# 如果安装后 moon 找不到，先确认 ~/.moon/bin 在 PATH 里
export PATH="$HOME/.moon/bin:$PATH"
moon version
```

注意：本机安装时官方脚本解压 core 库曾因 tar 的 chown 权限报错，
需要另外下载 core 包并用 `tar --no-same-owner` 解到
`~/.moon/lib/core`，详见 `SUBMISSION.md` 的“本地验证记录”。
这不是项目代码的问题，是本机工具链安装的 workaround。

```bash
cd moonbit-can-tool
moon test        # 15 个测试，全部通过
moon run cmd/main  # 演示：0x7DF 帧 + UDS 0x22 读 VIN + 正/负响应
moon check
moon fmt
```

## 演示输出（`moon run cmd/main`，节选）

```text
can-uds-tool demo
CAN 0x7DF request: UDS ReadDataByIdentifier 0xF190 (VIN)
[34, 241, 144]
frame id:
2015
encoded (demo wire format):
[0, 0, 7, 223, 3, 34, 241, 144]
UDS service 0x22 is:
ReadDataByIdentifier
VIN data bytes from that response:
[87, 65, 85]
demo done
```

## 文件结构

```text
moonbit-can-tool/
├── can-uds-tool.mbt        # 库：CAN + UDS 解析、构造
├── can-uds-tool_test.mbt   # 黑盒测试（只用公开 API，11 个测试）
├── can-uds-tool_wbtest.mbt # 白盒测试（内部 helper，4 个测试）
├── cmd/main/main.mbt       # 演示入口
├── cmd/main/moon.pkg       # 演示入口依赖本库
├── moon.mod                # 模块：17848657412jx/moonbit-can-tool
├── README.mbt.md           # 本文件
├── SUBMISSION.md           # 报名草稿 + jane 还要自己做的步骤
└── LICENSE                 # Apache-2.0
```

## AI 使用说明

代码、测试与文档由 AI（Muse）辅助生成，参赛者需在提交前自己
读一遍、跑一遍 `moon test` / `moon run cmd/main`，并能解释
技术选择：为什么用经典 CAN 而不是 CAN FD、为什么数据用
`Array[Int]`（每元素 0–255）而不是 `Byte`、为什么演示线格式
不是真实总线格式、UDS 正响应为什么是请求服务 + 0x40。
按赛事规则，AI 可以参与代码生成、接口设计、测试和文档，
但目标、路径与质量必须由参赛者掌握。

## 许可证

Apache-2.0，见 `LICENSE`。
