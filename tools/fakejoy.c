// Mando falso SDL para prueba en Oracle: joystick virtual + inyeccion de
// eventos por guion temporal + captura PPM en SDL_GL_SwapWindow.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <SDL2/SDL.h>
#include <GL/gl.h>

static double t0 = 0;
static double now_s(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    double t = ts.tv_sec + ts.tv_nsec / 1e9;
    if (!t0) t0 = t;
    return t - t0;
}
// guion: tiempo, tipo(1=btn down,2=btn up,3=hat,4=ejeX,5=ejeY), valor
struct Ev { double t; int type; int val; int done; };
static struct Ev script[] = {
    {6,5,-20000,0},{6.7,5,0,0},          // cursor arriba a INICIAR JUEGO
    {8,1,4,0},{8.3,2,4,0},               // A clic
    {12,3,SDL_HAT_DOWN,0},{12.3,3,SDL_HAT_CENTERED,0},
    {14,1,4,0},{14.3,2,4,0},             // A clic siguiente pantalla
    {18,1,5,0},{18.3,2,5,0},             // B atras
    {21,1,11,0},{21.3,2,11,0},           // Start
    {0,0,0,1}
};
static int axisX = 0, axisY = 0;
int SDL_NumJoysticks(void) { return 1; }
const char *SDL_JoystickNameForIndex(int i) { (void)i; return "FakeH700"; }
SDL_Joystick *SDL_JoystickOpen(int i) { (void)i; return (SDL_Joystick*)0x1; }
int SDL_JoystickNumAxes(SDL_Joystick *j) { (void)j; return 4; }
int SDL_JoystickNumButtons(SDL_Joystick *j) { (void)j; return 12; }
int SDL_JoystickNumBalls(SDL_Joystick *j) { (void)j; return 0; }
int SDL_JoystickNumHats(SDL_Joystick *j) { (void)j; return 1; }
Sint16 SDL_JoystickGetAxis(SDL_Joystick *j, int a) { (void)j; return a==0?axisX:(a==1?axisY:0); }
SDL_bool SDL_JoystickGetAttached(SDL_Joystick *j) { (void)j; return SDL_TRUE; }
void SDL_JoystickClose(SDL_Joystick *j) { (void)j; }
SDL_JoystickID SDL_JoystickInstanceID(SDL_Joystick *j) { (void)j; return 0; }

int SDL_PollEvent(SDL_Event *ev) {
    double t = now_s();
    for (int i = 0; script[i].type; i++) {
        if (!script[i].done && t >= script[i].t) {
            script[i].done = 1;
            memset(ev, 0, sizeof(*ev));
            printf("FAKEJOY t=%.1f type=%d val=%d\n", t, script[i].type, script[i].val);
            fflush(stdout);
            if (script[i].type == 1 || script[i].type == 2) {
                ev->type = script[i].type == 1 ? SDL_JOYBUTTONDOWN : SDL_JOYBUTTONUP;
                ev->jbutton.which = 0; ev->jbutton.button = script[i].val;
                ev->jbutton.state = script[i].type == 1 ? SDL_PRESSED : SDL_RELEASED;
                return 1;
            }
            if (script[i].type == 3) {
                ev->type = SDL_JOYHATMOTION; ev->jhat.which = 0; ev->jhat.hat = 0;
                ev->jhat.value = script[i].val; return 1;
            }
            if (script[i].type == 4) axisX = script[i].val;
            if (script[i].type == 5) axisY = script[i].val;
            ev->type = SDL_JOYAXISMOTION; ev->jaxis.which = 0;
            ev->jaxis.axis = script[i].type - 4; ev->jaxis.value = script[i].val;
            return 1;
        }
    }
    static int (*real_poll)(SDL_Event*) = NULL;
    if (!real_poll) real_poll = dlsym(RTLD_NEXT, "SDL_PollEvent");
    return real_poll ? real_poll(ev) : 0;
}

static int shot = 0;
void SDL_GL_SwapWindow(SDL_Window *w) {
    static void (*real_swap)(SDL_Window*) = NULL;
    if (!real_swap) real_swap = dlsym(RTLD_NEXT, "SDL_GL_SwapWindow");
    double t = now_s();
    static double next = 5;
    if (t >= next && shot < 6) {
        next = t + 4; shot++;
        int W = 640, H = 480;
        unsigned char *px = malloc(W*H*3);
        glReadPixels(0, 0, W, H, GL_RGB, GL_UNSIGNED_BYTE, px);
        char name[64]; snprintf(name, sizeof name, "shot%d.ppm", shot);
        FILE *f = fopen(name, "wb");
        if (f) {
            fprintf(f, "P6\n%d %d\n255\n", W, H);
            for (int y = H-1; y >= 0; y--) fwrite(px + y*W*3, 1, W*3, f);
            fclose(f);
            printf("FAKEJOY shot %s t=%.1f\n", name, t); fflush(stdout);
        }
        free(px);
    }
    if (real_swap) real_swap(w);
}
