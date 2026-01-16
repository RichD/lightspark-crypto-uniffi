#!/usr/bin/env ruby
# frozen_string_literal: true

# Example usage of Lightspark Crypto Ruby bindings

# Set library path so Ruby can find the compiled Rust library
ENV['DYLD_LIBRARY_PATH'] = "#{File.dirname(__dir__)}/target/release:#{ENV['DYLD_LIBRARY_PATH']}"

# Load the generated bindings
require_relative 'lightspark_crypto'

puts "🔐 Lightspark Crypto Ruby Bindings Example"
puts "=" * 60

begin
  # Generate a random mnemonic
  puts "\n📝 Generate Random Mnemonic"
  mnemonic = LightsparkCrypto::Mnemonic.random
  phrase = mnemonic.as_string
  puts "Mnemonic: #{phrase}"
  puts "Words: #{phrase.split.length}"

  # Create seed from mnemonic
  puts "\n🌱 Create Seed"
  seed = LightsparkCrypto::Seed.from_mnemonic(mnemonic)
  puts "Seed: #{seed.as_bytes.length} bytes"

  # Create signer
  puts "\n🔑 Create Signer"
  signer = LightsparkCrypto::LightsparkSigner.new(seed, LightsparkCrypto::Network::REGTEST)
  master_key = signer.get_master_public_key
  puts "Master public key: #{master_key}"

  # Derive child key
  puts "\n👶 Derive Child Key (BIP32 path: m/0/0)"
  child_key = signer.derive_public_key("m/0/0")
  puts "Child key: #{child_key}"

  # Generate a keypair
  puts "\n🔐 Generate Keypair"
  keypair = LightsparkCrypto.generate_keypair
  puts "Public key: #{keypair.get_public_key.length} bytes"
  puts "Private key: #{keypair.get_private_key.length} bytes"

  puts "\n✅ Success! All operations completed."

rescue => e
  puts "\n❌ Error: #{e.class} - #{e.message}"
  puts "\nBacktrace:"
  puts e.backtrace.first(5)
  exit 1
end
