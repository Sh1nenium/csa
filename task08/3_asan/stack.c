int main(int argc, char **argv) {
    (void)argv;
    int local[100] = {0};
    return local[argc + 100];       /* stack-buffer-overflow, чтение */
}
