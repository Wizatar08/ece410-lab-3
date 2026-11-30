# Encryption Implementation (C)
```c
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
```

# Encryption Implementation (RISCV)
**Description**
Note that in general, the C function takes a general array. Before the algorithm starts it holds plaintext, the last line
in the algorithm shows that the ciphertext is then put back into the original array, overwriting the plaintext. 

v is an array of size 2, storing two 32 bit values for a total cipher block size of 64 bits. v is the PLAINTEXT
k is an array of size 4, storing four 32 bit values for a total of 128 bits. k is the ENCRYPTION KEY
delta is a constant value derived from the golden ratio, this should not be changed.

We have 32 registers available for use.

**Legend**
```
x5 = v0
x6 = v1
x7 = delta
x8 = k0
x9 = k1
x10 = k2
x11 = k3
x12 = i
x13 = 32
x14 = sum
x15 = intermediate 1
x16 = intermediate 2
```

## Detailed RISCV Code
```assembly
addi x12, x0, 0                                         -- Ensure R12 set to 0 (counter, i)
addi x14, x0, 0                                         -- Ensure R14 set to 0 (sum)
addi x13, x13, 32                                       -- Add 32 to initialized register 9 (max count)
-- TOTAL CYCLE COUNT : 9 Cycles

lw x5,  256(x0)                                         -- Load left side of plaintext (v0) into R5
lw x6,  260(x0)                                         -- Load right side of plaintext (v1) into R6
lw x7,  264(x0)                                         -- Load delta constant into R7
lw x8,  268(x0)                                         -- Load first part of key (k0) into R8
lw x9,  272(x0)                                         -- Load second part of key (k1) into R9
lw x10, 276(x0)                                         -- Load third part of key (k2) into R10
lw x11, 280(x0)                                         -- Load fouth part of key (k3) into R11
-- TOTAL CYCLE COUNT: 9 + 35 = 44 Cycles

-- Enter into for loop
beq  x12, x13, 84                                       -- Branch out of loop if finished, [# of isntructions to end loop times 4 + 4]
addi x12, x12, 1                                        -- If loop continues, add 1 to counter
add  x14, x14, x7                                       -- Add the delta to the sum

-- Start the modification process for v0, will need 2 intermediate registers for this process
    -- ((v1 << 4) + k0)
slli x15, x6, 4                                         -- (v1 << 4) = R15 opertaion, store in intermediate
add  x15, x15, x8                                       -- (R15 + k0) operation, store in intermediate
    -- (v1 + sum)
add  x16, x6, x14                                       -- (v1 + sum) = R16 operation, store in intermediate
    -- ((v1 << 4) + k0) ^ (v1 + sum) 
xor  x15, x15, x16                                      -- (R15 ^ R16) = R15 operation, store in intermediate
    -- ((v1 >> 5) + k1)
slri x16, x6, 5                                         -- (v1 >> 5) = R16 operation, store in intermediate
add  x16, x16, x9                                       -- (R16 + k1) = R16 operation, store in intermediate
    -- ((v1 << 4) + k0) ^ (v1 + sum) ^ ((v1 >> 5) + k1)
xor  x15, x16, x15                                      -- (R15 ^ R16) operation, store in intermediate
    -- v0 += ((v1 << 4) + k0) ^ (v1 + sum) ^ ((v1 >> 5) + k1)
add  x5, x5, x15                                        -- Add to v0

-- Reset intermediate R16 value
sub  x16, x16, x16

-- Start the modification process for v1, will need 2 intermediates again
    -- ((v0 << 4) + k2)
slli x15, x5, 4                                         -- (v0 << 4) = R15 opertaion, store in intermediate
add  x15, x15, x10                                      -- (R15 + k2) operation, store in intermediate
    -- (v0 + sum)
add  x16, x5, x14                                       -- (v0 + sum) = R16 operation, store in intermediate
    -- ((v0 << 4) + k2) ^ (v0 + sum)
xor  x15, x15, x16                                      -- (R15 ^ R16) = R15 operation, store in intermediate
    -- ((v0 >> 5) + k3)
srli x16, x5, 5                                         -- (v0 >> 5) = R16 operation, store in intermediate
add  x16, x16, x11                                      -- (R16 + k3) = R16 operation, store in intermediate
    -- ((v0 << 4) + k2) ^ (v0 + sum) ^ ((v0 >> 5) + k3)
xor  x15, x16, x15                                      -- (R15 ^ R16) operation, store in intermediate
add  x6, x6, x15                                        -- Add to v1

-- Will always branch back to start of loop if loop is entered
bne x12, x13, -80                                       -- Check R12 and R13, (20 instructions X 4 bytes = 80 Bytes)
-- End of loop
TOTAL CYCLE COUNT : 716 Cycles (After 32 loops)

-- Store encrypted data back in original locations for decryption algorithm
sw  x5, 256(x0)                                         -- Store top half of ciphertext back in original mem location 
sw  x6, 260(x0)                                         -- Store bottom half of ciphertext back in original mem location
TOTAL CYCLE COUNT : 724 Cycles

halt                                                    -- Lets halt the program for a big duration so we can see on the timing diagram
```

# Full Encryption Algorithm
```assembly
addi x12, x0, 0     
addi x14, x0, 0     
addi x13, x13, 32   
lw x5,  256(x0)     
lw x6,  260(x0)     
lw x7,  264(x0)     
lw x8,  268(x0)     
lw x9,  272(x0)     
lw x10, 276(x0)     
lw x11, 280(x0)     
beq  x12, x13, 84    
addi x12, x12, 1    
add  x14, x14, x7   
slli x15, x6, 4     
add  x15, x15, x8   
add  x16, x6, x14   
xor  x15, x15, x16  
slri x16, x6, 5     
add  x16, x16, x9   
xor  x15, x16, x15  
add  x5, x5, x15    
sub  x16, x16, x16
slli x15, x5, 4     
add  x15, x15, x10  
add  x16, x5, x14   
xor  x15, x15, x16  
srli x16, x5, 5     
add  x16, x16, x11  
xor  x15, x16, x15  
add  x6, x6, x15    
bne x12, x13, -80   
sw  x5, 256(x0)     
sw  x6, 260(x0)     
halt                
```
