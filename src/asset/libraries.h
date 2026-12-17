#pragma once

#include <cgltf.h>

#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

// what asset's sources take of the header only libraries beyond their headers: code over a library's implementation's
// internals, compiled with the implementations (asset/libraries.cpp)
namespace asset::libraries
{

// a json text's values (an extension's, which cgltf leaves as json), parsed with cgltf's jsmn (its implementation's). it
// views the text, which outlives it; its strings are as written (escapes kept)
class Json
{
public:
	// a value of the document, or none (false): a missing member, an element past the end, a text that didn't parse
	class Value
	{
	public:
		Value() noexcept = default;
		Value(const Json& json, int token) noexcept : myJson(&json), myToken(token) {}

		[[nodiscard]] explicit operator bool() const noexcept { return myJson != nullptr; }
		// an object's member by its key, none if it isn't an object or has no such member
		[[nodiscard]] Value operator[](std::string_view key) const;
		// an array's elements, none if it isn't an array
		[[nodiscard]] std::vector<Value> Elements() const;
		[[nodiscard]] bool IsObject() const noexcept;
		[[nodiscard]] std::optional<double> Number() const;
		[[nodiscard]] std::optional<bool> Bool() const;
		[[nodiscard]] std::optional<std::string_view> String() const;

	private:
		const Json* myJson = nullptr;
		int myToken = -1;
	};

	explicit Json(std::string_view text);

	// the document's value, none if the text didn't parse
	[[nodiscard]] Value Root() const noexcept { return myTokens.empty() ? Value{} : Value{*this, 0}; }

private:
	enum class Type : uint8_t
	{
		kUndefined,
		kObject,
		kArray,
		kString,
		kPrimitive,
	};

	struct Token
	{
		Type type = Type::kUndefined;
		ptrdiff_t start = 0;
		ptrdiff_t end = 0;
		int size = 0; // an object's members, an array's elements, a key's value (1)
	};

	// the token after token's subtree
	[[nodiscard]] int InternalSkip(int token) const noexcept;
	[[nodiscard]] std::string_view InternalText(int token) const noexcept;

	std::string_view myText;
	std::vector<Token> myTokens;
};

// KHR_animation_pointer: each animation's channels' pointers (empty where a channel has none), read from the json with
// cgltf's jsmn (its implementation's), since cgltf skips a channel target's extensions. JSON pointer escapes (~1, ~0)
// are undone per segment by asset/gltfimport.cpp's ParsePointer
[[nodiscard]] std::vector<std::vector<std::string>> AnimationPointers(const cgltf_data& data);

} // namespace asset::libraries
