# 使用示例

下面三个例子都可以用本库的公开 API 复现，数据来自 `moon run cmd/main` 的演示思路。

## 1. 读 VIN：UDS 0x22 读 DID 0xF190

请求：`build_read_data_by_identifier(0xF190)` 得到 `[0x22, 0xF1, 0x90]`。
把它装进 CAN 帧：`parse_can_frame(0x7DF, [0x02, 0x22, 0xF1, 0x90])`，其中第一个字节 `0x02` 是 UDS 长度字节的常见写法，本库不强制要求它。

收到正响应 `[0x62, 0xF1, 0x90, 0x57, 0x41, 0x55]` 后：
`parse_read_data_response([0x62, 0xF1, 0x90, 0x57, 0x41, 0x55], 0xF190)` 返回 `[0x57, 0x41, 0x55]`，即 ASCII 的 `WAU`。

## 2. 诊断会话 + TesterPresent 保活

```text
build_diagnostic_session(0x03)  // [0x10, 0x03]，进扩展会话
build_tester_present(true)      // [0x3E, 0x80]，抑制正响应
build_tester_present(false)     // [0x3E, 0x00]，需要正响应
```

正响应服务字节是请求 + 0x40：`0x10 -> 0x50`，`0x22 -> 0x62`，`0x3E -> 0x7E`。

## 3. 负响应：NRC 0x31 请求超出范围

收到 `[0x7F, 0x22, 0x31]` 时：
`parse_uds_response([0x7F, 0x22, 0x31], 0x22)` 返回 `is_positive: false`、`nrc: 0x31`，
`nrc_name(0x31)` 是 `RequestOutOfRange`。

## 4. 编码 / 解码往返（演示线格式）

```text
frame = parse_can_frame(0x7DF, [0x02, 0x01, 0x0C])
bytes = encode_can_frame(frame)   // [0, 0, 7, 223, 3, 2, 1, 12]
decode_can_frame(bytes)           // 回到原来的帧
```

注意：这个线格式是 4 字节大端 ID + 1 字节 DLC + 数据，只用于演示和测试往返，不是 ISO 11898 的位级帧格式。
