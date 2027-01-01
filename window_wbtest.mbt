// SPDX-License-Identifier: Apache-2.0

// Synthetic specification examples translated to typed API inputs.

// These are not JSON parser or CLI tests.

///|
test "01-current" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T11:30:00Z",
      passed: true,
    }),
    None,
  )

  assert_eq(actual.code, "EVIDENCE_CURRENT")

  assert_eq(actual.verdict, "PASS")

  assert_eq(actual.exit_code, 0)
}

///|
test "02-expiry-boundary" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T11:00:00Z",
      passed: true,
    }),
    None,
  )

  assert_eq(actual.code, "EVIDENCE_EXPIRED")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "03-wrong-version" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v1",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T11:30:00Z",
      passed: true,
    }),
    None,
  )

  assert_eq(actual.code, "VERSION_MISMATCH")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "04-active-waiver" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T10:00:00Z",
      passed: true,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-002",
      valid_from: "2027-01-15T11:00:00Z",
      expires_at: "2027-01-15T13:00:00Z",
      owner: "fictional-reviewer",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "EXPIRED_EVIDENCE_WAIVED")

  assert_eq(actual.verdict, "WAIVED")

  assert_eq(actual.exit_code, 3)
}

///|
test "05-waiver-expiry-boundary" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T10:00:00Z",
      passed: true,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-002",
      valid_from: "2027-01-15T11:00:00Z",
      expires_at: "2027-01-15T12:00:00Z",
      owner: "fictional-reviewer",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "WAIVER_EXPIRED")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "06-waiver-wrong-evidence" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T10:00:00Z",
      passed: true,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-001",
      valid_from: "2027-01-15T11:00:00Z",
      expires_at: "2027-01-15T13:00:00Z",
      owner: "fictional-reviewer",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "WAIVER_BINDING_MISMATCH")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "07-version-cannot-be-waived" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v1",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T10:00:00Z",
      passed: true,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-002",
      valid_from: "2027-01-15T11:00:00Z",
      expires_at: "2027-01-15T13:00:00Z",
      owner: "fictional-reviewer",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "VERSION_MISMATCH")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "08-missing-evidence" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    None,
    None,
  )

  assert_eq(actual.code, "EVIDENCE_MISSING")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "09-future-evidence" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T12:00:01Z",
      passed: true,
    }),
    None,
  )

  assert_eq(actual.code, "EVIDENCE_IN_FUTURE")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "10-failed-cannot-be-waived" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T10:00:00Z",
      passed: false,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-002",
      valid_from: "2027-01-15T11:00:00Z",
      expires_at: "2027-01-15T13:00:00Z",
      owner: "fictional-reviewer",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "EVIDENCE_FAILED")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "11-wrong-artifact" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-other-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T11:30:00Z",
      passed: true,
    }),
    None,
  )

  assert_eq(actual.code, "ARTIFACT_MISMATCH")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "12-wrong-criterion" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "lint",
      },
      observed_at: "2027-01-15T11:30:00Z",
      passed: true,
    }),
    None,
  )

  assert_eq(actual.code, "CRITERION_MISMATCH")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "13-waiver-not-active" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T10:00:00Z",
      passed: true,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-002",
      valid_from: "2027-01-15T12:00:01Z",
      expires_at: "2027-01-15T13:00:00Z",
      owner: "fictional-reviewer",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "WAIVER_NOT_ACTIVE")

  assert_eq(actual.verdict, "FAIL")

  assert_eq(actual.exit_code, 1)
}

///|
test "14-empty-owner" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T10:00:00Z",
      passed: true,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-002",
      valid_from: "2027-01-15T11:00:00Z",
      expires_at: "2027-01-15T13:00:00Z",
      owner: "",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "INVALID_INPUT")

  assert_eq(actual.verdict, "INVALID")

  assert_eq(actual.exit_code, 2)
}

///|
test "15-invalid-leap-day" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-02-29T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T11:30:00Z",
      passed: true,
    }),
    None,
  )

  assert_eq(actual.code, "INVALID_INPUT")

  assert_eq(actual.verdict, "INVALID")

  assert_eq(actual.exit_code, 2)
}

///|
test "16-age-out-of-range" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    2592001,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T11:30:00Z",
      passed: true,
    }),
    None,
  )

  assert_eq(actual.code, "INVALID_INPUT")

  assert_eq(actual.verdict, "INVALID")

  assert_eq(actual.exit_code, 2)
}

///|
test "17-current-ignores-expired-waiver" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T11:30:00Z",
      passed: true,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-002",
      valid_from: "2027-01-15T11:00:00Z",
      expires_at: "2027-01-15T12:00:00Z",
      owner: "fictional-reviewer",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "EVIDENCE_CURRENT")

  assert_eq(actual.verdict, "PASS")

  assert_eq(actual.exit_code, 0)
}

///|
test "18-waiver-start-boundary" {
  let actual = evaluate(
    {
      artifact_id: "fictional-widget",
      artifact_version: "rev:demo-v2",
      criterion_id: "unit-tests",
    },
    "2027-01-15T12:00:00Z",
    3600,
    Some({
      id: "fictional-evidence-002",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
      observed_at: "2027-01-15T10:00:00Z",
      passed: true,
    }),
    Some({
      id: "fictional-waiver-001",
      evidence_id: "fictional-evidence-002",
      valid_from: "2027-01-15T12:00:00Z",
      expires_at: "2027-01-15T13:00:00Z",
      owner: "fictional-reviewer",
      reason: "虚构示例：限定时间内接受旧测试结果，待补跑。",
      binding: {
        artifact_id: "fictional-widget",
        artifact_version: "rev:demo-v2",
        criterion_id: "unit-tests",
      },
    }),
  )

  assert_eq(actual.code, "EXPIRED_EVIDENCE_WAIVED")

  assert_eq(actual.verdict, "WAIVED")

  assert_eq(actual.exit_code, 3)
}

///|
test "UTC calendar and seconds beyond signed 32-bit range" {
  assert_eq(parse_utc("2000-01-01T00:00:00Z"), Some(0L))
  assert_eq(parse_utc("2000-02-29T00:00:00Z"), Some(5097600L))
  assert_eq(parse_utc("2000-03-01T00:00:00Z"), Some(5184000L))
  assert_eq(parse_utc("2099-12-31T23:59:59Z"), Some(3155759999L))
}

///|
test "invalid time spellings and calendar values" {
  for
    value in [
      "", "2100-01-01T00:00:00Z", "1999-12-31T23:59:59Z", "2027-02-29T00:00:00Z",
      "2027-04-31T00:00:00Z", "2027-00-01T00:00:00Z", "2027-01-00T00:00:00Z", "2027-01-01T24:00:00Z",
      "2027-01-01T00:60:00Z", "2027-01-01T00:00:60Z", "2027-01-01T00:00:00+00:00",
      "2027-01-01T00:00:00.0Z", "2027-01-01t00:00:00Z", "202x-01-01T00:00:00Z",
    ] {
    assert_eq(parse_utc(value), None)
  }
}

///|
test "identifier and Unicode reason boundaries" {
  assert_false(valid_id("bad name"))
  assert_false(valid_id("姓名"))
  assert_false(valid_reason("　 \t\n"))
  let chars : Array[String] = Array::make(500, "😀")
  assert_true(valid_reason(chars.join("")))
  chars.push("😀")
  assert_false(valid_reason(chars.join("")))
}
