// A pixel shader's DXIL compiled by WARP through a pipeline of its own, drawn once: whether the device is lost
// warprepro <d3d10warp.dll> <vertex.dxil> <pixel.dxil>
#define NOMINMAX
#include <windows.h>
#include <d3d12.h>
#include <d3d12shader.h>
#include <d3dcompiler.h>
#include <dxgi1_6.h>
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <fstream>
#include <string>
#include <vector>
#include "dxcapi.h"
#pragma comment(lib, "d3d12")
#pragma comment(lib, "dxgi")
#pragma comment(lib, "dxguid")
static std::vector<char> Read(const char* p) { std::ifstream f(p, std::ios::binary); return {std::istreambuf_iterator<char>(f), {}}; }
static void Check(HRESULT r, const char* w) { if (FAILED(r)) { printf("RESULT error %08lx %s\n", (unsigned long)r, w); fflush(stdout); ExitProcess(2); } }
static DWORD WINAPI Run(void* arguments)
{
	char** a = static_cast<char**>(arguments);
	auto start = std::chrono::steady_clock::now();
	auto seconds = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count(); };
	if (!LoadLibraryExA(a[1], nullptr, LOAD_WITH_ALTERED_SEARCH_PATH)) Check(E_FAIL, "warp");
	auto vs = Read(a[2]), ps = Read(a[3]);
	IDXGIFactory4* factory; Check(CreateDXGIFactory2(0, IID_PPV_ARGS(&factory)), "factory");
	IDXGIAdapter* adapter; Check(factory->EnumWarpAdapter(IID_PPV_ARGS(&adapter)), "adapter");
	ID3D12Device5* device; Check(D3D12CreateDevice(adapter, D3D_FEATURE_LEVEL_12_1, IID_PPV_ARGS(&device)), "device");
	auto create = (DxcCreateInstanceProc)GetProcAddress(LoadLibraryA("dxcompiler.dll"), "DxcCreateInstance");
	IDxcUtils* utils; Check(create(CLSID_DxcUtils, IID_PPV_ARGS(&utils)), "utils");
	DxcBuffer buffer{ps.data(), ps.size(), 0};
	ID3D12ShaderReflection* reflection; Check(utils->CreateReflection(&buffer, IID_PPV_ARGS(&reflection)), "reflection");
	D3D12_SHADER_DESC desc; reflection->GetDesc(&desc);
	std::vector<D3D12_DESCRIPTOR_RANGE1> views, samplers;
	std::vector<D3D12_SHADER_INPUT_BIND_DESC> binds;
	UINT viewCount = 0, samplerCount = 0;
	for (UINT i = 0; i < desc.BoundResources; i++)
	{
		D3D12_SHADER_INPUT_BIND_DESC b; reflection->GetResourceBindingDesc(i, &b);
		D3D12_DESCRIPTOR_RANGE1 r{};
		r.NumDescriptors = b.BindCount ? b.BindCount : 1024; r.BaseShaderRegister = b.BindPoint; r.RegisterSpace = b.Space;
		r.Flags = b.Type == D3D_SIT_SAMPLER ? D3D12_DESCRIPTOR_RANGE_FLAG_DESCRIPTORS_VOLATILE : D3D12_DESCRIPTOR_RANGE_FLAG_DESCRIPTORS_VOLATILE | D3D12_DESCRIPTOR_RANGE_FLAG_DATA_VOLATILE;
		b.BindCount = r.NumDescriptors;
		if (b.Type == D3D_SIT_SAMPLER) { r.RangeType = D3D12_DESCRIPTOR_RANGE_TYPE_SAMPLER; r.OffsetInDescriptorsFromTableStart = samplerCount; samplerCount += r.NumDescriptors; samplers.push_back(r); continue; }
		const bool uav = b.Type == D3D_SIT_UAV_RWTYPED || b.Type == D3D_SIT_UAV_RWSTRUCTURED || b.Type == D3D_SIT_UAV_RWBYTEADDRESS || b.Type == D3D_SIT_UAV_RWSTRUCTURED_WITH_COUNTER;
		r.RangeType = b.Type == D3D_SIT_CBUFFER ? D3D12_DESCRIPTOR_RANGE_TYPE_CBV : uav ? D3D12_DESCRIPTOR_RANGE_TYPE_UAV : D3D12_DESCRIPTOR_RANGE_TYPE_SRV;
		r.OffsetInDescriptorsFromTableStart = viewCount; viewCount += r.NumDescriptors; views.push_back(r); binds.push_back(b);
	}
	std::vector<D3D12_ROOT_PARAMETER1> parameters;
	for (auto* t : {&views, &samplers}) if (!t->empty())
	{ D3D12_ROOT_PARAMETER1 p{}; p.ParameterType = D3D12_ROOT_PARAMETER_TYPE_DESCRIPTOR_TABLE; p.DescriptorTable = {(UINT)t->size(), t->data()}; parameters.push_back(p); }
	D3D12_VERSIONED_ROOT_SIGNATURE_DESC rootDesc{D3D_ROOT_SIGNATURE_VERSION_1_1};
	rootDesc.Desc_1_1 = {(UINT)parameters.size(), parameters.data(), 0, nullptr, D3D12_ROOT_SIGNATURE_FLAG_NONE};
	ID3DBlob *blob, *error = nullptr;
	if (FAILED(D3D12SerializeVersionedRootSignature(&rootDesc, &blob, &error))) { printf("%s\n", error ? (char*)error->GetBufferPointer() : ""); Check(E_FAIL, "root signature"); }
	ID3D12RootSignature* root; Check(device->CreateRootSignature(0, blob->GetBufferPointer(), blob->GetBufferSize(), IID_PPV_ARGS(&root)), "root signature");
	D3D12_GRAPHICS_PIPELINE_STATE_DESC p{};
	p.pRootSignature = root; p.VS = {vs.data(), vs.size()}; p.PS = {ps.data(), ps.size()};
	p.SampleMask = ~0u; p.RasterizerState.FillMode = D3D12_FILL_MODE_SOLID; p.RasterizerState.CullMode = D3D12_CULL_MODE_NONE; p.RasterizerState.DepthClipEnable = TRUE;
	p.DepthStencilState.DepthEnable = TRUE; p.DepthStencilState.DepthFunc = D3D12_COMPARISON_FUNC_ALWAYS; p.DSVFormat = DXGI_FORMAT_D32_FLOAT;
	p.PrimitiveTopologyType = D3D12_PRIMITIVE_TOPOLOGY_TYPE_TRIANGLE; p.SampleDesc.Count = 1;
	D3D12_FEATURE_DATA_SHADER_MODEL model{D3D_SHADER_MODEL_6_8}; device->CheckFeatureSupport(D3D12_FEATURE_SHADER_MODEL, &model, sizeof model);
	printf("shader model %x, %u bindings, pixel shader %zu bytes, %u instructions\n", model.HighestShaderModel, desc.BoundResources, ps.size(), desc.InstructionCount); fflush(stdout);
	ID3D12PipelineState* pipeline; Check(device->CreateGraphicsPipelineState(&p, IID_PPV_ARGS(&pipeline)), "pipeline");
	printf("pipeline %.1f s, device %08lx\n", seconds(), (unsigned long)device->GetDeviceRemovedReason()); fflush(stdout);
	auto heap = [&](D3D12_DESCRIPTOR_HEAP_TYPE type, UINT count, bool visible) { D3D12_DESCRIPTOR_HEAP_DESC d{type, count, visible ? D3D12_DESCRIPTOR_HEAP_FLAG_SHADER_VISIBLE : D3D12_DESCRIPTOR_HEAP_FLAG_NONE}; ID3D12DescriptorHeap* h; Check(device->CreateDescriptorHeap(&d, IID_PPV_ARGS(&h)), "heap"); return h; };
	auto* viewHeap = heap(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV, std::max(viewCount, 1u), true);
	auto* samplerHeap = heap(D3D12_DESCRIPTOR_HEAP_TYPE_SAMPLER, std::max(samplerCount, 1u), true);
	auto* depthHeap = heap(D3D12_DESCRIPTOR_HEAP_TYPE_DSV, 1, false);
	const UINT step = device->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV);
	auto at = viewHeap->GetCPUDescriptorHandleForHeapStart();
	for (size_t i = 0; i < views.size(); i++) for (UINT n = 0; n < views[i].NumDescriptors; n++, at.ptr += step)
	{
		const auto& b = binds[i];
		if (views[i].RangeType == D3D12_DESCRIPTOR_RANGE_TYPE_CBV) { D3D12_CONSTANT_BUFFER_VIEW_DESC d{}; device->CreateConstantBufferView(&d, at); }
		else if (views[i].RangeType == D3D12_DESCRIPTOR_RANGE_TYPE_UAV)
		{ D3D12_UNORDERED_ACCESS_VIEW_DESC d{}; d.ViewDimension = D3D12_UAV_DIMENSION_BUFFER; d.Buffer.NumElements = 1; d.Buffer.StructureByteStride = b.NumSamples ? b.NumSamples : 4;
		  if (b.Type == D3D_SIT_UAV_RWTYPED) { d.Format = DXGI_FORMAT_R32_FLOAT; d.Buffer.StructureByteStride = 0; d.ViewDimension = (D3D12_UAV_DIMENSION)(b.Dimension == D3D_SRV_DIMENSION_TEXTURE3D ? D3D12_UAV_DIMENSION_TEXTURE3D : D3D12_UAV_DIMENSION_TEXTURE2D); d.Buffer = {}; }
		  device->CreateUnorderedAccessView(nullptr, nullptr, &d, at); }
		else
		{ D3D12_SHADER_RESOURCE_VIEW_DESC d{}; d.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
		  if (b.Type == D3D_SIT_RTACCELERATIONSTRUCTURE) { d.ViewDimension = D3D12_SRV_DIMENSION_RAYTRACING_ACCELERATION_STRUCTURE; }
		  else if (b.Type == D3D_SIT_TEXTURE) { d.Format = DXGI_FORMAT_R8G8B8A8_UNORM; if (b.Dimension == D3D_SRV_DIMENSION_TEXTURE3D) { d.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE3D; d.Texture3D.MipLevels = 1; } else if (b.Dimension == D3D_SRV_DIMENSION_TEXTURECUBE) { d.ViewDimension = D3D12_SRV_DIMENSION_TEXTURECUBE; d.TextureCube.MipLevels = 1; } else { d.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D; d.Texture2D.MipLevels = 1; } }
		  else { d.ViewDimension = D3D12_SRV_DIMENSION_BUFFER; d.Buffer.NumElements = 1; d.Buffer.StructureByteStride = b.NumSamples ? b.NumSamples : 4; }
		  device->CreateShaderResourceView(nullptr, &d, at); }
	}
	D3D12_HEAP_PROPERTIES properties{D3D12_HEAP_TYPE_DEFAULT};
	D3D12_RESOURCE_DESC texture{D3D12_RESOURCE_DIMENSION_TEXTURE2D, 0, 8, 8, 1, 1, DXGI_FORMAT_D32_FLOAT, {1, 0}, D3D12_TEXTURE_LAYOUT_UNKNOWN, D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL};
	ID3D12Resource* depth; Check(device->CreateCommittedResource(&properties, D3D12_HEAP_FLAG_NONE, &texture, D3D12_RESOURCE_STATE_DEPTH_WRITE, nullptr, IID_PPV_ARGS(&depth)), "depth");
	auto dsv = depthHeap->GetCPUDescriptorHandleForHeapStart(); device->CreateDepthStencilView(depth, nullptr, dsv);
	// (WARP reports the device it lost at the next memory mapped)
	D3D12_HEAP_PROPERTIES upload{D3D12_HEAP_TYPE_UPLOAD}; D3D12_RESOURCE_DESC bufferDesc{D3D12_RESOURCE_DIMENSION_BUFFER, 0, 65536, 1, 1, 1, DXGI_FORMAT_UNKNOWN, {1, 0}, D3D12_TEXTURE_LAYOUT_ROW_MAJOR};
	ID3D12Resource* mapped; Check(device->CreateCommittedResource(&upload, D3D12_HEAP_FLAG_NONE, &bufferDesc, D3D12_RESOURCE_STATE_GENERIC_READ, nullptr, IID_PPV_ARGS(&mapped)), "buffer");
	D3D12_COMMAND_QUEUE_DESC queueDesc{}; ID3D12CommandQueue* queue; Check(device->CreateCommandQueue(&queueDesc, IID_PPV_ARGS(&queue)), "queue");
	ID3D12CommandAllocator* allocator; Check(device->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT, IID_PPV_ARGS(&allocator)), "allocator");
	ID3D12GraphicsCommandList* list; Check(device->CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_DIRECT, allocator, pipeline, IID_PPV_ARGS(&list)), "list");
	ID3D12DescriptorHeap* heaps[]{viewHeap, samplerHeap}; list->SetDescriptorHeaps(2, heaps); list->SetGraphicsRootSignature(root);
	UINT parameter = 0; if (!views.empty()) list->SetGraphicsRootDescriptorTable(parameter++, viewHeap->GetGPUDescriptorHandleForHeapStart());
	if (!samplers.empty()) list->SetGraphicsRootDescriptorTable(parameter, samplerHeap->GetGPUDescriptorHandleForHeapStart());
	list->OMSetRenderTargets(0, nullptr, FALSE, &dsv); D3D12_VIEWPORT viewport{0, 0, 8, 8, 0, 1}; D3D12_RECT rect{0, 0, 8, 8}; list->RSSetViewports(1, &viewport); list->RSSetScissorRects(1, &rect);
	list->IASetPrimitiveTopology(D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST); list->DrawInstanced(3, 1, 0, 0); Check(list->Close(), "close");
	ID3D12CommandList* lists[]{list}; queue->ExecuteCommandLists(1, lists);
	ID3D12Fence* fence; Check(device->CreateFence(0, D3D12_FENCE_FLAG_NONE, IID_PPV_ARGS(&fence)), "fence"); queue->Signal(fence, 1); fence->SetEventOnCompletion(1, nullptr);
	void* data = nullptr; const HRESULT map = mapped->Map(0, nullptr, &data);
	const HRESULT removed = device->GetDeviceRemovedReason(); const HRESULT reason = removed != S_OK ? removed : map;
	printf("RESULT %s %08lx in %.1f s\n", reason == S_OK ? "passes" : "FAILS", (unsigned long)reason, seconds()); fflush(stdout);
	ExitProcess(reason == S_OK ? 0 : 1);
}
// (on a stack of 512 MB: WARP's compiler recurses block by block)
int main(int, char** a)
{
	HANDLE thread = CreateThread(nullptr, 512u << 20, Run, a, STACK_SIZE_PARAM_IS_A_RESERVATION, nullptr);
	WaitForSingleObject(thread, INFINITE);
	return 3;
}
