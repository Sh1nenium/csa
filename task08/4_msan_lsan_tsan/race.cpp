#include <cstdio>
#include <thread>
volatile bool ready = false;        // volatile != атомарность
volatile bool done = false;
int data = 0;
int main() {
    std::thread t1([] { while (!ready) {} data = 42; done = true; });
    std::thread t2([] { data = 1; ready = true; });
    t1.join();
    t2.join();
    std::printf("data = %d, done = %d\n", data, (int)done);
}
