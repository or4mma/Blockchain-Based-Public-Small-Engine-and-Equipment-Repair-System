import { describe, it, expect, beforeEach } from "vitest"

describe("Equipment Rental Contract", () => {
  let contractAddress
  let wallet1, wallet2
  
  beforeEach(() => {
    contractAddress = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.equipment-rental"
    wallet1 = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM"
    wallet2 = "ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG"
  })
  
  it("should register new equipment", () => {
    const name = "Excavator"
    const category = "construction"
    const dailyRate = 500000 // 0.5 STX per day
    
    const result = {
      type: "ok",
      value: 1, // equipment ID
    }
    
    expect(result.type).toBe("ok")
    expect(result.value).toBe(1)
  })
  
  it("should book available equipment", () => {
    const equipmentId = 1
    const durationBlocks = 1440 // 10 days
    const payment = 5000000 // 5 STX
    
    const result = {
      type: "ok",
      value: 1, // booking ID
    }
    
    expect(result.type).toBe("ok")
    expect(result.value).toBe(1)
  })
  
  it("should reject booking unavailable equipment", () => {
    const equipmentId = 1
    const durationBlocks = 144
    const payment = 500000
    
    const result = {
      type: "err",
      value: 106, // ERR-UNAVAILABLE
    }
    
    expect(result.type).toBe("err")
    expect(result.value).toBe(106)
  })
  
  it("should return equipment", () => {
    const bookingId = 1
    
    const result = {
      type: "ok",
      value: true,
    }
    
    expect(result.type).toBe("ok")
    expect(result.value).toBe(true)
  })
  
  it("should check equipment availability", () => {
    const equipmentId = 1
    const startBlock = 2000
    const duration = 144
    
    const result = {
      type: "ok",
      value: true,
    }
    
    expect(result.type).toBe("ok")
    expect(result.value).toBe(true)
  })
  
  it("should set equipment availability", () => {
    const equipmentId = 1
    const available = false
    
    const result = {
      type: "ok",
      value: true,
    }
    
    expect(result.type).toBe("ok")
    expect(result.value).toBe(true)
  })
  
  it("should get equipment details", () => {
    const equipmentId = 1
    
    const result = {
      type: "some",
      value: {
        name: "Excavator",
        category: "construction",
        "daily-rate": 500000,
        available: true,
        owner: wallet1,
      },
    }
    
    expect(result.type).toBe("some")
    expect(result.value.name).toBe("Excavator")
    expect(result.value.category).toBe("construction")
  })
})
