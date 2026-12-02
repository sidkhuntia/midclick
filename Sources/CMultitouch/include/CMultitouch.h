#ifndef CMULTITOUCH_H
#define CMULTITOUCH_H

#include <stdbool.h>
#include <stdint.h>

// Layout of the touch record MultitouchSupport hands to contact-frame callbacks.
typedef struct { float x, y; } MTPoint;
typedef struct { MTPoint position, velocity; } MTReadout;

typedef struct {
    int32_t frame;
    double timestamp;
    int32_t identifier;
    int32_t state;
    int32_t unknown3;
    int32_t unknown4;
    MTReadout normalized; // position 0...1 on the trackpad surface
    float size;
    int32_t zero1;
    float angle, majorAxis, minorAxis;
    MTReadout millimeters;
    int32_t zero2[2];
    float unknown5;
} MTTouch;

typedef int (*MTFrameCallback)(void *device, MTTouch *touches, int count, double timestamp, int frame);

/// Starts delivering touch frames from every trackpad. Returns the number of
/// devices started, or 0 if the framework is unavailable or no trackpad exists.
int mt_start(MTFrameCallback callback);

/// Stops delivery and releases the devices.
void mt_stop(void);

#endif
