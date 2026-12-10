/**
 * Tests for GoogleMap: the map (billed per draw) is drawn only after a click.
 */

import { fireEvent, render, screen } from "@testing-library/react";
import React from "react";

import { GoogleMap } from "./google_map";

const mapCtor = jest.fn();

beforeEach(() => {
  mapCtor.mockClear();
  globalThis.disableGoogleMaps = false;
  globalThis.google = {
    maps: {
      Map: jest.fn().mockImplementation(() => {
        mapCtor();
        return { setCenter: jest.fn() };
      }),
      Marker: jest.fn().mockImplementation(() => ({ setMap: jest.fn() })),
      MapTypeId: { ROADMAP: "roadmap" },
    },
  } as unknown as typeof google;
});

test("draws map only after Show map click", () => {
  render(<GoogleMap dcid="geoId/06" latLong={[37, -120]} />);
  expect(screen.getByText("Show map")).toBeTruthy();
  expect(mapCtor).not.toHaveBeenCalled();

  fireEvent.click(screen.getByText("Show map"));
  expect(screen.queryByText("Show map")).toBeNull();
  expect(mapCtor).toHaveBeenCalledTimes(1);
});

test("shows nothing when Google Maps is disabled", () => {
  globalThis.disableGoogleMaps = true;
  const { container } = render(
    <GoogleMap dcid="geoId/06" latLong={[37, -120]} />
  );
  expect(container.innerHTML).toBe("");
  expect(mapCtor).not.toHaveBeenCalled();
});
