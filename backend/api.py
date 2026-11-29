
from datetime import date, datetime, time, timedelta, timezone
from decimal import Decimal
from typing import Literal
from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field, model_validator
from sqlalchemy.orm import Session

from database import get_db
from repositories import TripRepository, ShipmentRepository


CityCode = Literal[
    "jeddah", "riyadh", "dammam", "makkah", "madinah",
    "taif", "abha", "tabuk", "khobar", "jubail",
    "buraidah", "hail", "jazan", "najran"
]


app = FastAPI(title="RIHL API")


app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"^http://(localhost|127\.0\.0\.1):\d+$",
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)


class TripIn(BaseModel):
    origin: CityCode
    destination: CityCode
    departure_date: date
    departure_time: time
    capacity_kg: Decimal = Field(gt=0, le=30000)

    cargo_type: Literal[
        "general", "food", "pharma", "electronics",
        "fragile", "furniture", "auto_parts", "clothing"
    ]

    temperature: Literal["ambient", "chilled", "frozen"]

    @model_validator(mode="after")
    def check_departure(self):
        saudi_time = timezone(timedelta(hours=3))

        departure = datetime.combine(
            self.departure_date,
            self.departure_time,
            tzinfo=saudi_time
        )

        if departure <= datetime.now(saudi_time):
            raise ValueError("Departure must be in the future")

        return self


class ShipmentIn(BaseModel):
    origin: CityCode
    destination: CityCode

    cargo_type: Literal[
        "general", "food", "pharma", "electronics",
        "fragile", "furniture", "auto_parts", "clothing"
    ]

    weight_kg: Decimal = Field(gt=0, le=30000)

    temperature: Literal[
        "ambient", "chilled", "frozen"
    ]

    delivery_date: date


@app.post("/trips", status_code=201)
def publish_trip(
    data: TripIn,
    db: Session = Depends(get_db)
):
    if data.origin == data.destination:
        raise HTTPException(
            status_code=422,
            detail="Origin and destination must be different"
        )

    trip = TripRepository(db).add(data.model_dump())

    return {
        "trip_id": trip.trip_id,
        "status": trip.status,
    }


@app.get("/trips/{trip_id}")
def get_trip(
    trip_id: int,
    db: Session = Depends(get_db)
):
    trip = TripRepository(db).get(trip_id)

    if trip is None:
        raise HTTPException(
            status_code=404,
            detail="Trip not found"
        )

    return {
        "trip_id": trip.trip_id,
        "origin": trip.origin,
        "destination": trip.destination,
        "departure_date": trip.departure_date,
        "departure_time": trip.departure_time,
        "capacity_kg": trip.capacity_kg,
        "cargo_type": trip.cargo_type,
        "temperature": trip.temperature,
        "status": trip.status,
    }


@app.post("/shipments", status_code=201)
def create_shipment(
    data: ShipmentIn,
    db: Session = Depends(get_db)
):
    if data.origin == data.destination:
        raise HTTPException(
            status_code=422,
            detail="Origin and destination must be different"
        )

    shipment = ShipmentRepository(db).add(
        data.model_dump()
    )

    return {
        "shipment_id": shipment.shipment_id,
        "status": shipment.status,
    }


@app.get("/shipments/{shipment_id}")
def get_shipment(
    shipment_id: int,
    db: Session = Depends(get_db)
):
    shipment = ShipmentRepository(db).get(shipment_id)

    if shipment is None:
        raise HTTPException(
            status_code=404,
            detail="Shipment not found"
        )

    return {
        "shipment_id": shipment.shipment_id,
        "origin": shipment.origin,
        "destination": shipment.destination,
        "cargo_type": shipment.cargo_type,
        "weight_kg": shipment.weight_kg,
        "temperature": shipment.temperature,
        "delivery_date": shipment.delivery_date,
        "status": shipment.status,
    }
