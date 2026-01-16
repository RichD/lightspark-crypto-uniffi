# Lightspark Crypto - Ruby Bindings

Ruby FFI bindings for the Lightspark cryptography library, generated via [UniFFI](https://mozilla.github.io/uniffi-rs/).

## Status

🚧 **Experimental** - Proof of concept demonstrating Ruby support for Lightspark's crypto operations.

## What Works

- ✅ Mnemonic generation (BIP39)
- ✅ Seed derivation from mnemonic
- ✅ HD wallet key derivation (BIP32)
- ✅ Master public key generation
- ✅ Child key derivation with derivation paths (e.g., `m/0/0`)
- ✅ Keypair generation (ECDSA)
- ✅ ECDSA signing and verification
- ✅ ECIES encryption and decryption
- ✅ Invoice signing (Lightning Network)
- ✅ Commitment point generation

## Known Limitations

- ❌ Remote signing webhook callbacks - UniFFI's Ruby bindings don't support callback interfaces
  - The `handle_remote_signing_webhook_event` function is disabled
  - See: [UniFFI Ruby callback limitation](https://mozilla.github.io/uniffi-rs/)

## Prerequisites

- Ruby 3.0+ (tested with Ruby 3.4.7)
- `ffi` gem
- Rust toolchain (for building)

## Building

```bash
# Install Ruby FFI gem
gem install ffi

# Build the Rust library
cargo build --release

# Create symlink (workaround for library naming mismatch)
cd target/release
ln -s liblightspark_crypto.dylib libuniffi_lightspark_crypto.dylib
cd ../..

# Generate Ruby bindings (already done)
cargo run --bin uniffi-bindgen generate \
  src/lightspark_crypto.udl \
  --language ruby \
  --out-dir lightspark-crypto-ruby
```

### Library Naming Issue

The generated bindings expect `libuniffi_lightspark_crypto.dylib` but Rust builds `liblightspark_crypto.dylib`. The symlink above is a workaround. For proper gem packaging, this needs to be resolved either in the build configuration or gem bundling.

## Usage

```ruby
require_relative 'lightspark_crypto'

# Set library path
ENV['DYLD_LIBRARY_PATH'] = "#{File.dirname(__dir__)}/target/release"

# Generate mnemonic
mnemonic = LightsparkCrypto::Mnemonic.random
puts mnemonic.as_string
# => "word1 word2 word3 ... word12"

# Create seed and signer
seed = LightsparkCrypto::Seed.from_mnemonic(mnemonic)
signer = LightsparkCrypto::LightsparkSigner.new(
  seed,
  LightsparkCrypto::Network::REGTEST
)

# Derive keys
master_key = signer.get_master_public_key
child_key = signer.derive_public_key("m/0/0")

# Sign a Lightning invoice
signature = signer.sign_invoice(unsigned_invoice_string)
```

## Running the Example

```bash
cd lightspark-crypto-ruby
ruby example.rb
```

## API Overview

### Mnemonic Generation

```ruby
# Generate random mnemonic
mnemonic = LightsparkCrypto::Mnemonic.random

# From existing phrase
mnemonic = LightsparkCrypto::Mnemonic.from_phrase("word1 word2 ...")

# From entropy
entropy = SecureRandom.random_bytes(32)
mnemonic = LightsparkCrypto::Mnemonic.from_entropy(entropy)

# Get phrase
phrase = mnemonic.as_string
```

### Seed & Signer

```ruby
# Create seed from mnemonic
seed = LightsparkCrypto::Seed.from_mnemonic(mnemonic)

# Or from raw bytes
seed = LightsparkCrypto::Seed.new(seed_bytes)

# Create signer for different networks
signer = LightsparkCrypto::LightsparkSigner.new(
  seed,
  LightsparkCrypto::Network::BITCOIN  # or TESTNET, REGTEST
)
```

### Key Derivation (BIP32)

```ruby
# Get master public key
master_key = signer.get_master_public_key

# Derive child keys using BIP32 paths
pubkey = signer.derive_public_key("m/44'/0'/0'/0/0")
privkey = signer.derive_private_key("m/44'/0'/0'/0/0")

# Hex format
pubkey_hex = signer.derive_public_key_hex("m/0/0")
```

### Cryptographic Operations

```ruby
# Generate keypair
keypair = LightsparkCrypto.generate_keypair
public_key = keypair.get_public_key
private_key = keypair.get_private_key

# ECDSA signing
message = "Hello Lightspark".bytes
signature = LightsparkCrypto.sign_ecdsa(message, private_key)
valid = LightsparkCrypto.verify_ecdsa(message, signature, public_key)

# ECIES encryption
ciphertext = LightsparkCrypto.encrypt_ecies(message, public_key)
plaintext = LightsparkCrypto.decrypt_ecies(ciphertext, private_key)
```

### Lightning Network Operations

```ruby
# Sign Lightning invoice
signature = signer.sign_invoice(unsigned_invoice)
recovery_id = signature.get_recovery_id
sig_bytes = signature.get_signature

# Generate preimage for HTLC
nonce = signer.generate_preimage_nonce
preimage = signer.generate_preimage(nonce)
payment_hash = signer.generate_preimage_hash(nonce)

# Commitment points (for channel operations)
point = signer.get_per_commitment_point("m/0", 0)
secret = signer.release_per_commitment_secret("m/0", 0)
```

## Architecture Notes

This implementation uses:
- **UniFFI** for auto-generating Ruby FFI bindings from the Rust interface definition
- **Rust** for core cryptographic operations (performance + safety)
- **Ruby FFI** for calling into the compiled Rust library

The approach mirrors Lightspark's Python, Swift, and Kotlin SDKs, which all use the same Rust crypto core with language-specific bindings.

## Changes Made

To support Ruby bindings, the following modification was required:

1. **Commented out callback interface** in `src/lightspark_crypto.udl`:
   - `callback interface Validation` (lines 60-62)
   - `handle_remote_signing_webhook_event()` function (lines 24-30)
   - Reason: UniFFI's Ruby bindings don't support callback interfaces (legacy limitation)

## Next Steps

To productionize this as a gem:

- [ ] Package as a Ruby gem with proper gemspec
- [ ] Build native libraries for multiple platforms (x86_64-linux, aarch64-linux, x86_64-darwin, arm64-darwin)
- [ ] Distribute platform-specific gems (similar to `nokogiri` pattern)
- [ ] Add comprehensive test suite (RSpec)
- [ ] Add CI/CD for automated builds
- [ ] Submit PR to upstream lightspark-crypto-uniffi

## Contributing

This was created as an exploration of adding Ruby support to Lightspark's crypto library.

If Lightspark is interested in official Ruby support:
- The bindings generation works
- Core crypto operations are functional
- Would need callback interface support or alternative approach for webhooks

## Resources

- [UniFFI Documentation](https://mozilla.github.io/uniffi-rs/)
- [Lightspark Crypto UniFFI](https://github.com/lightsparkdev/lightspark-crypto-uniffi)
- [Ruby FFI](https://github.com/ffi/ffi)

## License

Same as parent repository (lightspark-crypto-uniffi).

---

Generated by: Weekend exploration of UniFFI Ruby bindings
Date: January 2026
Ruby Version: 3.4.7
UniFFI Version: 0.28.3
