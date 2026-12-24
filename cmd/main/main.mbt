///|
/// Demo entry point for can-uds-tool.
/// Run with `moon run cmd/main` from the project root.
/// It parses one real-world-style example end to end:
/// a diagnostic CAN frame carrying a UDS ReadDataByIdentifier
/// request for DID 0xF190 (VIN), and a matching positive response.
fn main {
  println("can-uds-tool demo")
  println("CAN 0x7DF request: UDS ReadDataByIdentifier 0xF190 (VIN)")
  let request = @lib.build_read_data_by_identifier(0xF190).unwrap()
  println(request)
  let frame = @lib.parse_can_frame(0x7DF, request).unwrap()
  println("frame id:")
  println(frame.id)
  println("frame is_extended:")
  println(frame.is_extended)
  println("frame data:")
  println(frame.data)
  println("encoded (demo wire format):")
  println(@lib.encode_can_frame(frame))
  println("UDS service 0x22 is:")
  println(@lib.uds_service_name(0x22))
  println("positive response to 0x22 is service byte:")
  println(@lib.uds_positive_response_service(0x22))
  let response = @lib.parse_uds_response(
    [0x62, 0xF1, 0x90, 0x57, 0x41, 0x55],
    0x22,
  ).unwrap()
  println("response is_positive:")
  println(response.is_positive)
  println("response service:")
  println(response.service)
  println("response payload:")
  println(response.payload)
  println("VIN data bytes from that response:")
  println(
    @lib.parse_read_data_response([0x62, 0xF1, 0x90, 0x57, 0x41, 0x55], 0xF190).unwrap(),
  )
  println("negative response 0x7F 0x22 0x31 means:")
  println(@lib.nrc_name(0x31))
  println("demo done")
}
