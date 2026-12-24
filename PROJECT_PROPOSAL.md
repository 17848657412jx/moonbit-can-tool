# moonbit-can-tool · 项目申报书

## 项目简介

`moonbit-can-tool` 是一个用 MoonBit 实现的经典 CAN（ISO 11898-1）帧解析与 UDS（ISO 14229-1）请求 / 响应解析小工具库，面向正在学习 CAN、UDS、RTOS 与嵌入式的学生。项目边界很小、能跑、能测、不堆功能。

仓库：https://github.com/17848657412jx/moonbit-can-tool
模块：`17848657412jx/moonbit-can-tool`
参赛形式：个人独立参赛；方向：工具库（协议库）。

## 核心功能

- 经典 CAN：11 位标准 ID（0–0x7FF）与 29 位扩展 ID（0–0x1FFFFFFF）校验；数据帧 / 远程帧（RTR）构造；DLC 0–8、每字节 0–255 校验。
- 编码 / 解码往返：`encode_can_frame` / `decode_can_frame`，演示线格式为 4 字节大端 ID + 1 字节 DLC + 数据，文档已明确说明这不是 ISO 11898 位级帧格式，只用于可测试的往返。
- UDS：服务名查询（0x10、0x11、0x22、0x27、0x2E、0x31、0x3E 等）；正响应服务字节为请求 + 0x40；正 / 负响应解析（0x7F）与 NRC 名查询；常用请求构造 `build_diagnostic_session`、`build_tester_present`、`build_read_data_by_identifier`（如 DID 0xF190 读 VIN）、`build_ecu_reset`，以及 `parse_read_data_response`（只取 DID 后面的数据）。
- 测试与演示：黑盒测试 11 个 + 白盒测试 4 个，共 15 个，`moon test` 全部通过；`moon run cmd/main` 可复现演示（0x7DF 帧、UDS 0x22 读 VIN、正 / 负响应）。工具链 `moon 0.1.20261218` 验证通过，`moon check` / `moon fmt` 通过。
- 诚实说明：不支持 CAN FD（DLC 超过 8 会被拒绝）；不直接读写真实 CAN 总线 / 硬件，没有 socketCAN、串口或 USB-CAN 代码，解析的是已拿到内存里的帧字节。

## 预期使用场景

1. **课堂 / 自学 CAN 与 UDS**：学生用它校验 CAN ID、构造 UDS 请求、解析正 / 负响应与 NRC，对照 ISO 11898-1 / ISO 14229-1 理解协议，不用先搭硬件。
2. **上位机解析与单元测试参考**：做上位机解析、写协议层单元测试时，直接复用解析与构造逻辑，或照着它的测试写法给自己的 RTOS / 嵌入式项目写测试。
3. **嵌入式课程设计 / 毕设的协议层起点**：以它为协议层参考，扩展自己项目的诊断会话、读 DID、TesterPresent 等功能，再接真实总线驱动。

## 原创 / 移植说明

本项目为原创开发，不是移植项目。代码、测试与文档由 AI（Muse）辅助生成，参赛者已在 README 中如实声明，并须自己读一遍、跑一遍 `moon test` / `moon run cmd/main`，能解释技术选择：为什么用经典 CAN 而不是 CAN FD、为什么数据用 `Array[Int]`（每元素 0–255）而不是 `Byte`、为什么演示线格式不是真实总线格式、UDS 正响应为什么是请求服务 + 0x40。许可证：Apache-2.0。

## 提交记录

仓库地址：https://github.com/17848657412jx/moonbit-can-tool
