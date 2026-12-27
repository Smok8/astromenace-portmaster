/* Stub libsndio.so.7 para AstroMenace PortMaster.
   El libopenal empaquetado (Ubuntu) enlaza libsndio, ausente en Knulli,
   y la real arrastraria libbsd. OpenAL se fuerza a ALSA
   (ALSOFT_DRIVERS=alsa), asi que el backend sndio nunca se usa:
   sio_open devuelve NULL y OpenAL lo descarta. */
#include <stddef.h>
struct sio_hdl;
struct sio_par;
struct sio_hdl *sio_open(const char *name, unsigned mode, int nbio) {
    (void)name; (void)mode; (void)nbio; return NULL;
}
void sio_close(struct sio_hdl *hdl) { (void)hdl; }
int sio_setpar(struct sio_hdl *hdl, struct sio_par *par) { (void)hdl; (void)par; return 0; }
int sio_getpar(struct sio_hdl *hdl, struct sio_par *par) { (void)hdl; (void)par; return 0; }
int sio_start(struct sio_hdl *hdl) { (void)hdl; return 0; }
int sio_stop(struct sio_hdl *hdl) { (void)hdl; return 0; }
size_t sio_write(struct sio_hdl *hdl, const void *buf, size_t nbytes) {
    (void)hdl; (void)buf; (void)nbytes; return 0;
}
size_t sio_read(struct sio_hdl *hdl, void *buf, size_t nbytes) {
    (void)hdl; (void)buf; (void)nbytes; return 0;
}
void sio_initpar(struct sio_par *par) { (void)par; }
