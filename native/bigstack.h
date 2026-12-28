/* Threads with 8 MB of stack, as on Linux. macOS gives a thread 512 KB
 * and Android 1 MB; Ethereal's search needs more than 512 KB and stopped
 * at its first move on every Mac. Put before each source file with
 * "-include"; the engine's own sources stay as they are. */
#ifndef BC_BIGSTACK_H
#define BC_BIGSTACK_H
#include <pthread.h>
static inline int bc_pthread_create(pthread_t *thread, const pthread_attr_t *given,
                                    void *(*start)(void *), void *arg) {
  pthread_attr_t attr;
  int result;
  if (given) return pthread_create(thread, given, start, arg);
  if (pthread_attr_init(&attr)) return pthread_create(thread, given, start, arg);
  pthread_attr_setstacksize(&attr, 8u << 20);
  result = pthread_create(thread, &attr, start, arg);
  pthread_attr_destroy(&attr);
  return result;
}
#define pthread_create bc_pthread_create
#endif
