"""
ALL CODE IS PROPITERY TO THIS USER. THANK YOU FOR THE RESPECT, GUARDIAN.
"""

from __future__ import annotations

import os
import sqlite3
from contextlib import asynccontextmanager, contextmanager
from datetime import date, timedelta
from enum import Enum
from typing import Iterator, Optional

from fastapi import Depends, FastAPI, Header, HTTPException, Query, status
from pydantic import BaseModel, ConfigDict, Field

DB_PATH = os.environ.get("FLEET_DB", "fleet.db")
API_KEY = os.environ.get("FLEET_API_KEY", "demo-key")

# Simplified compliance thresholds (federal baseline; states vary).
MAX_GROSS_WEIGHT_LBS = 80_000      # 23 U.S.C. 127 interstate gross weight limit
MAX_STANDARD_TRAILER_FT = 53       # longest trailer most states allow without a permit
INSPECTION_INTERVAL_DAYS = 365     # 49 CFR 396.17 periodic (annual) inspection


class CDLClass(str, Enum):
    A = "A"
    B = "B"
    C = "C"


class TrailerType(str, Enum):
    dry_van = "dry_van"
    reefer = "reefer"
    flatbed = "flatbed"
    tanker = "tanker"
    step_deck = "step_deck"


class ShipmentStatus(str, Enum):
    scheduled = "scheduled"
    in_transit = "in_transit"
    delivered = "delivered"
    cancelled = "cancelled"


class ShipmentBase(BaseModel):
    truck_number: str = Field(..., pattern=r"^TRK-\d{4}$", examples=["TRK-1042"])
    driver_employee_id: str = Field(..., pattern=r"^EMP-\d{5}$", examples=["EMP-00123"])
    driver_name: str = Field(..., min_length=1, max_length=100, examples=["Jordan Reyes"])
    cdl_class: CDLClass = CDLClass.A
    shipping_weight_lbs: int = Field(..., gt=0, le=200_000,
                                     description="Gross weight as scaled (truck + trailer + cargo)")
    trailer_length_ft: int = Field(..., ge=20, le=60, examples=[53])
    trailer_type: TrailerType = TrailerType.dry_van
    usdot_number: str = Field(..., pattern=r"^\d{1,8}$", examples=["3141592"])
    mc_number: Optional[str] = Field(None, pattern=r"^MC-\d{1,7}$", examples=["MC-123456"])
    last_inspection_date: date
    origin: str = Field(..., min_length=1, max_length=100)
    destination: str = Field(..., min_length=1, max_length=100)
    status: ShipmentStatus = ShipmentStatus.scheduled


class ShipmentCreate(ShipmentBase):
    pass


class ShipmentUpdate(BaseModel):
    """Every field optional: send only what changes."""
    truck_number: Optional[str] = Field(None, pattern=r"^TRK-\d{4}$")
    driver_employee_id: Optional[str] = Field(None, pattern=r"^EMP-\d{5}$")
    driver_name: Optional[str] = Field(None, min_length=1, max_length=100)
    cdl_class: Optional[CDLClass] = None
    shipping_weight_lbs: Optional[int] = Field(None, gt=0, le=200_000)
    trailer_length_ft: Optional[int] = Field(None, ge=20, le=60)
    trailer_type: Optional[TrailerType] = None
    usdot_number: Optional[str] = Field(None, pattern=r"^\d{1,8}$")
    mc_number: Optional[str] = Field(None, pattern=r"^MC-\d{1,7}$")
    last_inspection_date: Optional[date] = None
    origin: Optional[str] = Field(None, min_length=1, max_length=100)
    destination: Optional[str] = Field(None, min_length=1, max_length=100)
    status: Optional[ShipmentStatus] = None
