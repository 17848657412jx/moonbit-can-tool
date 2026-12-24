///|
/// Blackbox tests: they use only the public API, through
/// `@moonbit-can-tool`, exactly as a user of the library would.
test "standard CAN id is valid, extended id is valid" {
  assert_true(@moonbit-can-tool.is_standard_id(0x7DF))
  assert_true(@moonbit-can-tool.is_standard_id(0x7FF))
  assert_true(!@moonbit-can-tool.is_standard_id(0x800))
  assert_true(@moonbit-can-tool.is_extended_id(0x18DAF110))
  assert_true(!@moonbit-can-tool.is_extended_id(0x20000000))
  assert_true(!@moonbit-can-tool.is_extended_id(-1))
}

///|
test "parse a standard CAN data frame" {
  let frame = @moonbit-can-tool.parse_can_frame(0x7DF, [0x02, 0x01, 0x0C]).unwrap()
  assert_eq(frame.id, 0x7DF)
  assert_eq(frame.is_extended, false)
  assert_eq(frame.is_remote, false)
  assert_eq(frame.data.length(), 3)
  assert_eq(frame.data[1], 0x01)
}

///|
test "parse an extended CAN data frame" {
  let frame = @moonbit-can-tool.parse_can_frame(0x18DAF110, [
    0x03, 0x22, 0xF1, 0x90,
  ]).unwrap()
  assert_eq(frame.id, 0x18DAF110)
  assert_eq(frame.is_extended, true)
  assert_eq(frame.data.length(), 4)
}

///|
test "CAN frame rejects bad id, too much data, bad bytes" {
  assert_eq(
    @moonbit-can-tool.parse_can_frame(0x20000000, [0x01]),
    Err(@moonbit-can-tool.InvalidId),
  )
  assert_eq(
    @moonbit-can-tool.parse_can_frame(0x123, [0, 1, 2, 3, 4, 5, 6, 7, 8]),
    Err(@moonbit-can-tool.DataTooLong),
  )
  assert_eq(
    @moonbit-can-tool.parse_can_frame(0x123, [256]),
    Err(@moonbit-can-tool.InvalidDataByte),
  )
  assert_eq(
    @moonbit-can-tool.parse_can_frame(0x123, [-1]),
    Err(@moonbit-can-tool.InvalidDataByte),
  )
}

///|
test "remote frame carries a DLC and no data" {
  let frame = @moonbit-can-tool.parse_can_frame_remote(0x7E8, 8).unwrap()
  assert_eq(frame.is_remote, true)
  assert_eq(frame.data.length(), 0)
  assert_eq(@moonbit-can-tool.can_frame_data_length(frame), 0)
  assert_eq(
    @moonbit-can-tool.parse_can_frame_remote(0x7E8, 9),
    Err(@moonbit-can-tool.InvalidDlc),
  )
}

///|
test "encode and decode round trip" {
  let frame = @moonbit-can-tool.parse_can_frame(0x18DAF110, [
    0x02, 0x01, 0x0C, 0x00,
  ]).unwrap()
  let bytes = @moonbit-can-tool.encode_can_frame(frame)
  assert_eq(bytes.length(), 9)
  assert_eq(bytes[4], 4)
  let decoded = @moonbit-can-tool.decode_can_frame(bytes).unwrap()
  assert_eq(decoded, frame)
  assert_eq(
    @moonbit-can-tool.decode_can_frame([0x00, 0x00]),
    Err(@moonbit-can-tool.DataTooShort),
  )
}

///|
test "UDS service names and positive response byte" {
  assert_eq(@moonbit-can-tool.uds_service_name(0x22), "ReadDataByIdentifier")
  assert_eq(@moonbit-can-tool.uds_service_name(0x3E), "TesterPresent")
  assert_eq(@moonbit-can-tool.uds_service_name(0x99), "Unknown")
  assert_eq(@moonbit-can-tool.uds_positive_response_service(0x22), 0x62)
  assert_eq(@moonbit-can-tool.uds_positive_response_service(0x10), 0x50)
}

///|
test "parse a positive UDS response" {
  let response = @moonbit-can-tool.parse_uds_response(
    [0x62, 0xF1, 0x90, 0x31, 0x32],
    0x22,
  ).unwrap()
  assert_eq(response.is_positive, true)
  assert_eq(response.service, 0x22)
  assert_eq(response.nrc, 0)
  assert_eq(response.payload, [0xF1, 0x90, 0x31, 0x32])
  assert_true(@moonbit-can-tool.is_positive_response([0x62, 0xF1], 0x22))
  assert_true(!@moonbit-can-tool.is_positive_response([0x62, 0xF1], 0x10))
}

///|
test "parse a negative UDS response" {
  let response = @moonbit-can-tool.parse_uds_response([0x7F, 0x22, 0x31], 0x22).unwrap()
  assert_eq(response.is_positive, false)
  assert_eq(response.service, 0x22)
  assert_eq(response.nrc, 0x31)
  assert_eq(@moonbit-can-tool.nrc_name(0x31), "RequestOutOfRange")
  assert_eq(@moonbit-can-tool.nrc_name(0x78), "ResponsePending")
  assert_true(@moonbit-can-tool.is_negative_response([0x7F, 0x22, 0x31]))
  assert_true(!@moonbit-can-tool.is_negative_response([0x62, 0xF1]))
  assert_eq(
    @moonbit-can-tool.parse_uds_response([0x7F, 0x10, 0x31], 0x22),
    Err(@moonbit-can-tool.UnexpectedResponse),
  )
}

///|
test "build UDS requests" {
  assert_eq(@moonbit-can-tool.build_diagnostic_session(0x03), Ok([0x10, 0x03]))
  assert_eq(@moonbit-can-tool.build_tester_present(true), [0x3E, 0x80])
  assert_eq(@moonbit-can-tool.build_tester_present(false), [0x3E, 0x00])
  assert_eq(
    @moonbit-can-tool.build_read_data_by_identifier(0xF190),
    Ok([0x22, 0xF1, 0x90]),
  )
  assert_eq(@moonbit-can-tool.build_ecu_reset(0x01), Ok([0x11, 0x01]))
  assert_eq(
    @moonbit-can-tool.build_read_data_by_identifier(0x10000),
    Err(@moonbit-can-tool.InvalidId),
  )
}

///|
test "parse a ReadDataByIdentifier response and take only the data" {
  let data = @moonbit-can-tool.parse_read_data_response(
    [0x62, 0xF1, 0x90, 0x57, 0x41, 0x55],
    0xF190,
  ).unwrap()
  assert_eq(data, [0x57, 0x41, 0x55])
  assert_eq(
    @moonbit-can-tool.parse_read_data_response([0x62, 0xF1, 0x91, 0x00], 0xF190),
    Err(@moonbit-can-tool.UnexpectedResponse),
  )
}
