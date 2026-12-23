#import <Foundation/Foundation.h>

typedef NS_ENUM(unsigned long long, ICRAppearance) {
    ICRAppearanceLight = 0,
    ICRAppearanceDark = 1,
    ICRAppearanceTinted = 2,
};

typedef NS_ENUM(long long, ICRIconDeviceClass) {
    ICRIconDeviceClassUniversal = 0,
    ICRIconDeviceClassPhone = 1,
    ICRIconDeviceClassPad = 2,
    ICRIconDeviceClassTV = 3,
    ICRIconDeviceClassCar = 4,
    ICRIconDeviceClassWatch = 5,
    ICRIconDeviceClassMarketing = 6,
    ICRIconDeviceClassMac = 7,
    ICRIconDeviceClassVision = 8,
};

typedef NS_ENUM(long long, ICRDesignGeneration) {
    ICRDesignGeneration26 = 1,
    ICRDesignGeneration27 = 2,
};

typedef struct ICRUnitSphericalCoordinates {
    double azimuth;
    double elevation;
} ICRUnitSphericalCoordinates;

typedef struct ICRUnitCartesianCoordinates {
    double x;
    double y;
    double z;
} ICRUnitCartesianCoordinates;
