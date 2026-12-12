#include "my_application.h"

/// Runs the single-instance GTK application until the editor closes.
int main(int argc, char** argv) {
  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
