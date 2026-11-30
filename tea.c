#include <stdio.h>
#include <stdint.h>

void encrypt (uint32_t v[2], const uint32_t k[4]) {
    uint32_t v0=v[0], v1=v[1], sum=0, i;           /* set up */
    uint32_t delta=0x9E3779B9;                     /* a key schedule constant */
    uint32_t k0=k[0], k1=k[1], k2=k[2], k3=k[3];   /* cache key */
    for (i=0; i<32; i++) {                         /* basic cycle start */
        sum += delta;
        v0 += ((v1<<4) + k0) ^ (v1 + sum) ^ ((v1>>5) + k1);
        v1 += ((v0<<4) + k2) ^ (v0 + sum) ^ ((v0>>5) + k3);
    }                                              /* end cycle */
    v[0]=v0; v[1]=v1;
}

int main()
{

    uint32_t test[2] = {
        0xFEEDFACE,
        0xDEADBEEF
    };

    uint32_t key[4] = {
        0x00112233,
        0x44556677,
        0x8899AABB,
        0xCCDDEEFF,
    };

    printf("Plaintext Input\n");
    printf("v0 (HEX) : %08X\n", test[0]);
    printf("v1 (HEX) : %08X\n\n", test[1]);

    encrypt(test, key);

    printf("Encrypted Output (Ciphertext)\n");
    printf("v0 (HEX) : %08X\n", test[0]);
    printf("v1 (HEX) : %08X", test[1]);

}