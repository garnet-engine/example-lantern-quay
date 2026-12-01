// Generated from Island::SHORE by Island.shore_slang (island.cr). Do not edit.
module shore;

public float quayShore(float2 p) {
    if (p.y < -37.0) return length(p - float2(clamp(p.x, -22.0, -16.0), -37.0));
    if (p.y <= -36.81) {
        float t = (p.y - (-37.0)) / 0.18999863;
        float west = abs(p.x - lerp(-22.0, -22.76, t)) * 0.24253389;
        float east = abs(p.x - lerp(-16.0, -15.24, t)) * 0.24253389;
        return min(west, east);
    }
    if (p.y <= -36.19) {
        float t = (p.y - (-36.81)) / 0.62000275;
        float west = abs(p.x - lerp(-22.76, -25.24, t)) * 0.24253668;
        float east = abs(p.x - lerp(-15.24, -12.76, t)) * 0.24253668;
        return min(west, east);
    }
    if (p.y <= -35.24) {
        float t = (p.y - (-36.19)) / 0.94999695;
        float west = abs(p.x - lerp(-25.24, -26.57, t)) * 0.58123696;
        float east = abs(p.x - lerp(-12.76, -10.86, t)) * 0.44721234;
        return min(west, east);
    }
    if (p.y <= -32.76) {
        float t = (p.y - (-35.24)) / 2.4800034;
        float west = abs(p.x - lerp(-26.57, -28.43, t)) * 0.80000025;
        float east = abs(p.x - lerp(-10.86, -7.14, t)) * 0.55470073;
        return min(west, east);
    }
    if (p.y <= -31.24) {
        float t = (p.y - (-32.76)) / 1.5199986;
        float west = abs(p.x - lerp(-28.43, -28.81, t)) * 0.97014254;
        float east = abs(p.x - lerp(-7.14, -5.62, t)) * 0.7071064;
        return min(west, east);
    }
    if (p.y <= -28.76) {
        float t = (p.y - (-31.24)) / 2.4799995;
        float west = abs(p.x - lerp(-28.81, -28.19, t)) * 0.9701426;
        float east = abs(p.x - lerp(-5.62, -4.38, t)) * 0.8944271;
        return min(west, east);
    }
    if (p.y <= -27.43) {
        float t = (p.y - (-28.76)) / 1.3299999;
        float west = abs(p.x - lerp(-28.19, -27.62, t)) * 0.9191451;
        float east = abs(p.x - lerp(-4.38, -3.43, t)) * 0.81373346;
        return min(west, east);
    }
    if (p.y <= -25.57) {
        float t = (p.y - (-27.43)) / 1.8600006;
        float west = abs(p.x - lerp(-27.62, -26.38, t)) * 0.83204997;
        float east = abs(p.x - lerp(-3.43, -1.5699999, t)) * 0.7071068;
        return min(west, east);
    }
    if (p.y <= -24.24) {
        float t = (p.y - (-25.57)) / 1.3299999;
        float west = abs(p.x - lerp(-26.38, -25.43, t)) * 0.81373376;
        float east = abs(p.x - lerp(-1.5699999, 1.3179998, t)) * 0.41830015;
        return min(west, east);
    }
    if (p.y <= -21.76) {
        float t = (p.y - (-24.24)) / 2.4799995;
        float west = abs(p.x - lerp(-25.43, -23.57, t)) * 0.79999983;
        float east = abs(p.x - lerp(1.3179998, 8.882, t)) * 0.31155062;
        return min(west, east);
    }
    if (p.y <= -20.525) {
        float t = (p.y - (-21.76)) / 1.2350006;
        float west = abs(p.x - lerp(-23.57, -22.81, t)) * 0.85165834;
        float east = abs(p.x - lerp(8.882, 11.789, t)) * 0.39101347;
        return min(west, east);
    }
    if (p.y <= -18.975) {
        float t = (p.y - (-20.525)) / 1.5499992;
        float west = abs(p.x - lerp(-22.81, -22.19, t)) * 0.92847687;
        float east = abs(p.x - lerp(11.789, 13.711, t)) * 0.62775207;
        return min(west, east);
    }
    if (p.y <= -17.645) {
        float t = (p.y - (-18.975)) / 1.3299999;
        float west = abs(p.x - lerp(-22.19, -21.62, t)) * 0.9191451;
        float east = abs(p.x - lerp(13.711, 14.509, t)) * 0.8574931;
        return min(west, east);
    }
    if (p.y <= -14.855) {
        float t = (p.y - (-17.645)) / 2.790001;
        float west = abs(p.x - lerp(-21.62, -20.38, t)) * 0.9138114;
        float east = abs(p.x - lerp(14.509, 15.191, t)) * 0.971399;
        return min(west, east);
    }
    if (p.y <= -13.24) {
        float t = (p.y - (-14.855)) / 1.6149998;
        float west = abs(p.x - lerp(-20.38, -19.81, t)) * 0.9429904;
        float east = abs(p.x - lerp(15.191, 15.323999, t)) * 0.99662626;
        return min(west, east);
    }
    if (p.y <= -10.76) {
        float t = (p.y - (-13.24)) / 2.4799995;
        float west = abs(p.x - lerp(-19.81, -19.19, t)) * 0.9701426;
        float east = abs(p.x - lerp(15.323999, 15.076, t)) * 0.9950372;
        return min(west, east);
    }
    if (p.y <= -9.43) {
        float t = (p.y - (-10.76)) / 1.3299999;
        float west = abs(p.x - lerp(-19.19, -18.81, t)) * 0.9615237;
        float east = abs(p.x - lerp(15.076, 14.335, t)) * 0.87356794;
        return min(west, east);
    }
    if (p.y <= -7.5699997) {
        float t = (p.y - (-9.43)) / 1.8600006;
        float west = abs(p.x - lerp(-18.81, -18.19, t)) * 0.9486835;
        float east = abs(p.x - lerp(14.335, 12.165, t)) * 0.6507915;
        return min(west, east);
    }
    if (p.y <= -6.24) {
        float t = (p.y - (-7.5699997)) / 1.3299999;
        float west = abs(p.x - lerp(-18.19, -17.81, t)) * 0.9615237;
        float east = abs(p.x - lerp(12.165, 11.006, t)) * 0.7539094;
        return min(west, east);
    }
    if (p.y <= -3.76) {
        float t = (p.y - (-6.24)) / 2.4799998;
        float west = abs(p.x - lerp(-17.81, -17.19, t)) * 0.9701426;
        float east = abs(p.x - lerp(11.006, 9.393999, t)) * 0.8384435;
        return min(west, east);
    }
    if (p.y <= -1.6700001) {
        float t = (p.y - (-3.76)) / 2.09;
        float west = abs(p.x - lerp(-17.19, -17.0, t)) * 0.9958932;
        float east = abs(p.x - lerp(9.393999, 8.9, t)) * 0.97318465;
        return min(west, east);
    }
    if (p.y <= 2.67) {
        float t = (p.y - (-1.6700001)) / 4.34;
        float west = abs(p.x - lerp(-17.0, -17.0, t)) * 1.0;
        float east = abs(p.x - lerp(8.9, 8.9, t)) * 1.0;
        return min(west, east);
    }
    if (p.y <= 4.57) {
        float t = (p.y - (2.67)) / 1.9000001;
        float west = abs(p.x - lerp(-17.0, -16.677, t)) * 0.9858558;
        float east = abs(p.x - lerp(8.9, 8.823999, t)) * 0.999201;
        return min(west, east);
    }
    if (p.y <= 6.4300003) {
        float t = (p.y - (4.57)) / 1.8600001;
        float west = abs(p.x - lerp(-16.677, -15.623, t)) * 0.87002224;
        float east = abs(p.x - lerp(8.823999, 8.576, t)) * 0.9912279;
        return min(west, east);
    }
    if (p.y <= 7.38) {
        float t = (p.y - (6.4300003)) / 0.9499998;
        float west = abs(p.x - lerp(-15.623, -14.255, t)) * 0.5703957;
        float east = abs(p.x - lerp(8.576, 8.139, t)) * 0.9084903;
        return min(west, east);
    }
    if (p.y <= 8.62) {
        float t = (p.y - (7.38)) / 1.2399998;
        float west = abs(p.x - lerp(-14.255, -10.845, t)) * 0.34174302;
        float east = abs(p.x - lerp(8.139, 6.961, t)) * 0.72499937;
        return min(west, east);
    }
    if (p.y <= 9.19) {
        float t = (p.y - (8.62)) / 0.5699997;
        float west = abs(p.x - lerp(-10.845, -8.5460005, t)) * 0.24064764;
        float east = abs(p.x - lerp(6.961, 5.422, t)) * 0.34731418;
        return min(west, east);
    }
    if (p.y <= 9.81) {
        float t = (p.y - (9.19)) / 0.62000084;
        float west = abs(p.x - lerp(-8.5460005, -4.454, t)) * 0.14980556;
        float east = abs(p.x - lerp(5.422, 1.5780001, t)) * 0.15923266;
        return min(west, east);
    }
    if (p.y <= 10.0) {
        float t = (p.y - (9.81)) / 0.18999958;
        float west = abs(p.x - lerp(-4.454, -3.2, t)) * 0.14980507;
        float east = abs(p.x - lerp(1.5780001, 0.4, t)) * 0.1592321;
        return min(west, east);
    }
    return length(p - float2(clamp(p.x, -3.2, 0.4), 10.0));
}
