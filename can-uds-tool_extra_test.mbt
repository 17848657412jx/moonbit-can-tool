///|
/// Extra blackbox tests: edge cases added after the first submission
/// draft, covering empty frames, DLC 0 remote frames, unknown
/// services / NRCs, and invalid builder arguments.
test "empty data frame and DLC 0 remote frame" {
  let frame = @moonbit-can-tool.parse_can_frame(0x7DF, []).unwrap()
  assert_eq(frame.data.length(), 0)
  assert_eq(@moonbit-can-tool.can_frame_data_length(frame), 0)
  let remote = @moonbit-can-tool.parse_can_frame_remote(0x7E8, 0).unwrap()
  assert_eq(remote.is_remote, true)
  assert_eq(remote.data.length(), 0)
}

///|
test "unknown service and unknown NRC names" {
  assert_eq(@moonbit-can-tool.uds_service_name(0x99), "Unknown")
  assert_eq(@moonbit-can-tool.uds_service_name(0x2F), "Unknown")
  assert_eq(@moonbit-can-tool.nrc_name(0x99), "Unknown")
  assert_eq(@moonbit-can-tool.nrc_name(0x00), "Unknown")
}

///|
test "builders reject out-of-range arguments" {
  assert_eq(
    @moonbit-can-tool.build_diagnostic_session(256),
    Err(@moonbit-can-tool.InvalidDataByte),
  )
  assert_eq(
    @moonbit-can-tool.build_diagnostic_session(-1),
    Err(@moonbit-can-tool.InvalidDataByte),
  )
  assert_eq(
    @moonbit-can-tool.build_ecu_reset(256),
    Err(@moonbit-can-tool.InvalidDataByte),
  )
}

///|
test "decode rejects invalid DLC" {
  assert_eq(
    @moonbit-can-tool.decode_can_frame([
      0, 0, 7, 223, 9, 1, 2, 3, 4, 5, 6, 7, 8, 9,
    ]),
    Err(@moonbit-can-tool.InvalidDlc),
  )
}
