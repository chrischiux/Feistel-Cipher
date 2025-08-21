def feistel_cipher(key, plaintext):
    # Split plaintext into two 8-bit halves
    left_half = plaintext >> 8
    right_half = plaintext & 0xFF

    # Perform 3 rounds of Feistel encryption
    for i in range(4):
        # Generate the round key by left shifting the key bits
        round_key = ((key << i) & 0xFF) | (key >> (8 - i))

        # Apply the Feistel function
        temp = left_half ^ (~right_half & 0xFF)
        left_half = right_half
        right_half = temp ^ round_key

    # Combine the two halves and return the ciphertext
    ciphertext = (left_half << 8) | right_half
    return ciphertext

key = 0b00000000  # 8-bit key
plaintext = 0b0000000000000000  # 16-bit integer

ciphertext = feistel_cipher(key, plaintext)

print("Plaintext: ", bin(plaintext))
print("Ciphertext:", bin(ciphertext))