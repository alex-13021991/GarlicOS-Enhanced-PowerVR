#include <functional>
#include <unistd.h>
#include <cstring>
#include <cstdlib>
#include <cstdio>
#ifdef PVZ_RG35XX
#include <pthread.h>
#include <sched.h>
#include <cstdio>

#endif
/*
 * Portions of this file are based on the PopCap Games Framework
 * Copyright (C) 2005-2009 PopCap Games, Inc.
 *
 * Copyright (C) 2026 Zhou Qiankang <wszqkzqk@qq.com>
 *
 * SPDX-License-Identifier: LGPL-3.0-or-later AND LicenseRef-PopCap
 *
 * This file is part of PvZ-Portable.
 *
 * PvZ-Portable is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Lesser General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * PvZ-Portable is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU Lesser General Public License for more details.
 *
 * You should have received a copy of the GNU Lesser General Public License
 * along with PvZ-Portable. If not, see <https://www.gnu.org/licenses/>.
 */

#include "SDLSoundManager.h"
#include "SDLSoundInstance.h"
#include "paklib/PakInterface.h"
#include <memory>
#include <vector>

using namespace Sexy;

#ifdef PVZ_RG35XX
static void RgAudioPostMix(void*, Uint8*, int) {
    static thread_local bool configured=false;
    if (configured) return;
    configured=true;
    cpu_set_t mask;
    CPU_ZERO(&mask); CPU_SET(2,&mask);
    pthread_setaffinity_np(pthread_self(),sizeof(mask),&mask);
}
#endif

SDLSoundManager::SDLSoundManager()
{
	mInitializedMixer = false;
	mLastReleaseTick = 0;
	mMasterVolume = 1.0;
	mMixerFreq = 0;
	mMixerFormat = 0;
	mMixerChannels = 0;

	int i;

	for (i = 0; i < MAX_SOURCE_SOUNDS; i++)
	{
		mSourceSounds[i] = nullptr;
		mBaseVolumes[i] = 1;
		mBasePans[i] = 0;
	}

	if (SDL_InitSubSystem(SDL_INIT_AUDIO))
	{
		Sexy::LogInfoLn("Failed to initialize SDL audio subsystem");
		return;
	}

	if (Mix_OpenAudio(44100, AUDIO_S16SYS, 2, 2048))
	{
		Sexy::LogInfoLn("Failed to initialize SDL mixer");
		return;
	}
    #ifdef PVZ_RG35XX
    Mix_SetPostMix(RgAudioPostMix,nullptr);
    #endif
	mInitializedMixer = true;

	Mix_QuerySpec(&mMixerFreq, &mMixerFormat, &mMixerChannels);
#ifdef PVZ_RG35XX
#endif
	Mix_AllocateChannels(MAX_CHANNELS);
}

SDLSoundManager::~SDLSoundManager()
{
	// Must precede Mix_CloseAudio(): ~SDLSoundInstance and loaded chunks need active mixer
	ReleaseChannels();
	ReleaseSounds();
	if (mInitializedMixer)
		Mix_CloseAudio();

	if (SDL_WasInit(SDL_INIT_AUDIO))
		SDL_QuitSubSystem(SDL_INIT_AUDIO);
}

bool SDLSoundManager::Initialized()
{
	return SDL_WasInit(SDL_INIT_AUDIO) && mInitializedMixer;
}

static bool DecodeAU20(const std::string& theFilename, Mix_Chunk*& result)
{
	std::unique_ptr<PFILE, decltype(&p_fclose)> fp(p_fopen(theFilename.c_str(), "rb"), &p_fclose);

	if (fp == nullptr)
		return false;

	char aHeaderId[5];
	aHeaderId[4] = '\0';
	p_fread(aHeaderId, 1, 4, fp.get());
	if ((!strcmp(aHeaderId, ".snd")) == 0)
		return false;

	uint32_t aHeaderSize;
	p_fread(&aHeaderSize, 4, 1, fp.get());
	aHeaderSize = FromBE32(aHeaderSize);

	uint32_t aDataSize;
	p_fread(&aDataSize, 4, 1, fp.get());
	aDataSize = FromBE32(aDataSize);

	uint32_t anEncoding;
	p_fread(&anEncoding, 4, 1, fp.get());
	anEncoding = FromBE32(anEncoding);

	uint32_t aSampleRate;
	p_fread(&aSampleRate, 4, 1, fp.get());
	aSampleRate = FromBE32(aSampleRate);

	uint32_t aChannelCount;
	p_fread(&aChannelCount, 4, 1, fp.get());
	aChannelCount = FromBE32(aChannelCount);

	p_fseek(fp.get(), aHeaderSize, SEEK_SET);

	bool ulaw = false;

	uint32_t aSrcBitCount = 8;
	uint32_t aBitCount = 16;
	switch (anEncoding)
	{
	case 1:
		aSrcBitCount = 8;
		aBitCount = 16;
		ulaw = true;
		break;
	case 2:
		aSrcBitCount = 8;
		aBitCount = 8;
		break;

	/*
	Support these formats?

	case 3:
		aBitCount = 16;
		break;
	case 4:
		aBitCount = 24;
		break;
	case 5:
		aBitCount = 32;
		break;*/

	default:
		return false;
	}

	uint32_t aDestSize = aDataSize * aBitCount/aSrcBitCount;

	std::unique_ptr<Mix_Chunk, decltype(&SDL_free)> aMixChunk((Mix_Chunk*)SDL_malloc(sizeof(Mix_Chunk)), &SDL_free);
	std::unique_ptr<uint8_t, decltype(&SDL_free)> aDest((uint8_t*)SDL_malloc(aDestSize), &SDL_free);
	std::vector<uint8_t> aSrcBuffer(aDataSize);

	uint32_t aReadSize = p_fread(aSrcBuffer.data(), 1, aDataSize, fp.get());

	if (ulaw)
	{
		short* aDestBuffer = (short*)aDest.get();

		for (ulong i = 0; i < aDataSize; i++)
		{
			int ch = aSrcBuffer[i];

			int sign = (ch < 128) ? -1 : 1;
			ch = ch | 0x80;
			if (ch > 239)
				ch = ((0xF0 | 15) - ch) * 2;
			else if (ch > 223)
				ch = (((0xE0 | 15) - ch) * 4) + 32;
			else if (ch > 207)
				ch = (((0xD0 | 15) - ch) * 8) + 96;
			else if (ch > 191)
				ch = (((0xC0 | 15) - ch) * 16) + 224;
			else if (ch > 175)
				ch = (((0xB0 | 15) - ch) * 32) + 480;
			else if (ch > 159)
				ch = (((0xA0 | 15) - ch) * 64) + 992;
			else if (ch > 143)
				ch = (((0x90 | 15) - ch) * 128) + 2016;
			else if (ch > 128)
				ch = (((0x80 | 15) - ch) * 256) + 4064;
			else
				ch = 0xff;

			aDestBuffer[i] = sign * ch * 4;
		}
	}
	else
		memcpy(aDest.get(), aSrcBuffer.data(), aDataSize);

	if (aReadSize != aDataSize)
	{
		return false;
	}

	int freq; uint16_t format; int channels;
	int srcfreq; uint16_t srcformat; int srcchannels;
	Mix_QuerySpec(&freq, &format, &channels);
	srcfreq = 8000; srcformat = AUDIO_S16SYS; srcchannels = 1;

	// https://github.com/libsdl-org/SDL_mixer/blob/SDL2/src/mixer.c#L852
	// Build the audio converter and create conversion buffers
	SDL_AudioCVT wavecvt;
	if (SDL_BuildAudioCVT(&wavecvt,
			srcformat, srcchannels, srcfreq,
			format, channels, freq) < 0)
	{
		return false;
	}
	uint32_t samplesize = ((srcformat & 0xFF)/8)*srcchannels;
	wavecvt.len = aDestSize & ~(samplesize - 1);
	wavecvt.buf = (uint8_t*)SDL_calloc(1, wavecvt.len*wavecvt.len_mult);
	std::unique_ptr<uint8_t, decltype(&SDL_free)> aBufGuard(wavecvt.buf, &SDL_free);
	if (wavecvt.buf == nullptr)
	{
		Mix_OutOfMemory();
		return false;
	}
	SDL_memcpy(wavecvt.buf, aDest.get(), wavecvt.len);
	aDest.reset();

	// Run the audio converter
	if (SDL_ConvertAudio(&wavecvt) < 0) {
		return false;
	}

	uint8_t* aResized = (uint8_t*)SDL_realloc(aBufGuard.get(), wavecvt.len_cvt);
	if (aResized == nullptr) {
		aMixChunk->abuf = aBufGuard.release();
	} else {
		aBufGuard.release();
		aMixChunk->abuf = aResized;
	}
	aMixChunk->alen = wavecvt.len_cvt;
	aMixChunk->allocated = 1;
	aMixChunk->volume = 128;

	result = aMixChunk.release();
	return true;
}

bool SDLSoundManager::LoadAUSound(intptr_t id, const std::string& name)
{
    Mix_Chunk *c=nullptr;
    if (!DecodeAU20(name,c)) return false;
    mSourceSounds[id]=c;
    return true;
}

constexpr const char* gSoundFormats[] = {".wav", ".mp3", ".ogg"};

bool SDLSoundManager::LoadSound(intptr_t theSfxID, const std::string& theFilename)
{
	std::lock_guard<std::recursive_mutex> lock(mCacheMutex);
	if ((theSfxID < 0) || (theSfxID >= MAX_SOURCE_SOUNDS))
		return false;

	ReleaseSound(theSfxID);

	if (!Initialized())
		return true;

	mSourceFileNames[theSfxID] = theFilename;

#ifdef LOW_MEMORY
	for (const char* aFormat : gSoundFormats)
	{
		if (PFILE* fp = p_fopen((theFilename + aFormat).c_str(), "rb"))
		{
			p_fclose(fp);
			return true;
		}
	}
	if (PFILE* fp = p_fopen((theFilename + ".au").c_str(), "rb"))
	{
		p_fclose(fp);
		return true;
	}
	mSourceFileNames[theSfxID].clear();
	return false;
#else
	return DecodeSound(theSfxID, theFilename);
#endif
}

// Test21. Fixed little-endian index, one file handle. Access under mCacheMutex.
struct Bank19 {
    struct Entry { char name[56]; Uint32 offset, bytes; };
    static_assert(sizeof(Entry)==64);
    Entry index[168]{};
    FILE *fp=nullptr;
    std::atomic<bool> ready{false};
    void open() {
        if (fp) return;
        FILE *f=std::fopen("sounds.pcm","rb");
        if (!f) return;
        char h[16];
        if (std::fread(h,1,16,f)==16 && !std::memcmp(h,header,16)
            && std::fread(index,1,sizeof(index),f)==sizeof(index)
            && !std::memcmp(index,expected,sizeof(index))
            && !std::fseek(f,0,SEEK_END) && std::ftell(f)==47680348) { fp=f; ready.store(true); }
        else std::fclose(f);
    }
    inline static constexpr Entry expected[168]={
#include "PcmIndex20.inc"
    };
    inline static constexpr Uint32 header[]={0x505A5650,0x39314D43,168,44100};
    ~Bank19(){ if (fp) std::fclose(fp); }
    Mix_Chunk* read(const char *base) {
        if (!ready.load()) return nullptr;
        for (const auto &e:index) {
            if (SDL_strcasecmp(base,e.name)) continue;
            if (std::fseek(fp,e.offset,SEEK_SET)) return nullptr;
            Uint8 *data=static_cast<Uint8*>(SDL_malloc(e.bytes));
            if (!data) return nullptr;
            auto *chunk=std::fread(data,1,e.bytes,fp)==e.bytes ? Mix_QuickLoad_RAW(data,e.bytes) : nullptr;
            if (chunk) chunk->allocated=1;
            else SDL_free(data);
            return chunk;
        }
        return nullptr;
    }
};

static Bank19& GetBank20()
{
    static Bank19 bank;
    return bank;
}

// Called once in the resource loader, before LoadingSounds. No live SFX slots used.
static bool Bake20(FILE *out, const std::function<bool(int)>& progress)
{
    if (std::fwrite(Bank19::header,1,16,out)!=16 ||
        std::fwrite(Bank19::expected,64,168,out)!=168) return false;
    int count=0;
    for (const auto &e: Bank19::expected) {
        if (!progress(count++)) return false;
        std::string path=std::string("sounds/")+e.name;
        Mix_Chunk *raw=nullptr;
        if (auto *f=p_fopen((path+".ogg").c_str(),"rb")) {
            std::unique_ptr<PFILE,decltype(&p_fclose)> file(f,&p_fclose);
            p_fseek(f,0,SEEK_END);
            long len=p_ftell(f);
            if (len<=0 || len>2097152) return false;
            p_fseek(f,0,SEEK_SET);
            std::vector<Uint8> bytes(len);
            if (p_fread(bytes.data(),1,len,f)!=size_t(len)) return false;
            raw=Mix_LoadWAV_RW(SDL_RWFromConstMem(bytes.data(),len),1);
        } else DecodeAU20(path+".au",raw);
        std::unique_ptr<Mix_Chunk,decltype(&Mix_FreeChunk)> chunk(raw,&Mix_FreeChunk);
        if (!raw || raw->alen!=e.bytes || std::fwrite(raw->abuf,1,e.bytes,out)!=e.bytes) {

            return false;
        }
    }
    return std::ftell(out)==47680348 && !std::fflush(out) && !fsync(fileno(out));
}

void PrepareBank20(const std::function<bool(int)>& progress)
{
    const char *mode=std::getenv("PVZ_WAVE");
    if (!mode || std::strcmp(mode,"pcm")) return;
    auto &bank=GetBank20();
    bank.open();
    if (bank.fp) {  return; }
    int freq, channels; Uint16 fmt;
    if (!Mix_QuerySpec(&freq,&fmt,&channels) || freq!=44100 || fmt!=AUDIO_S16LSB || channels!=2) {
         return;
    }

    const char *tmp="sounds.pcm.tmp";
    if (auto *f=std::fopen(tmp,"wb")) {
        bool ok=Bake20(f,progress);
        if (std::fclose(f)) ok=false;
        if (ok && !std::rename(tmp,"sounds.pcm")) bank.open();
        else std::remove(tmp);
    }

}

bool SDLSoundManager::DecodeSound(intptr_t theSfxID, const std::string& theFilename)
{
	std::lock_guard<std::recursive_mutex> lock(mCacheMutex);
	const char *wave=theFilename.c_str();
	for (auto p=wave; *p; ++p) if (*p==47 || *p==92) wave=p+1;
	const char *mode=wave ? std::getenv("PVZ_WAVE") : nullptr;
	const bool pcm=mode && !std::strcmp(mode,"pcm");
	if (pcm && mMixerFreq==44100 && mMixerChannels==2 && mMixerFormat==AUDIO_S16LSB)
		{
		auto &bank=GetBank20();
		mSourceSounds[theSfxID]=bank.read(wave);
	}
	if (!mSourceSounds[theSfxID]) for (const char* aFormat : gSoundFormats)
	{
		std::string aFilename = theFilename + aFormat;

		PFILE *fp = p_fopen(aFilename.c_str(), "rb");
		if (!fp)
			continue;

		p_fseek(fp, 0, SEEK_END);
		size_t fileSize = p_ftell(fp);
		p_fseek(fp, 0, SEEK_SET);
		std::vector<uint8_t> data(fileSize);
		p_fread(data.data(), 1, fileSize, fp);
		p_fclose(fp);

		mSourceSounds[theSfxID] = Mix_LoadWAV_RW(SDL_RWFromConstMem(data.data(), fileSize), 1);

		if (mSourceSounds[theSfxID]) break;
	}

	if (!mSourceSounds[theSfxID])
		LoadAUSound(theSfxID, theFilename + ".au");

	if (auto* chunk = mSourceSounds[theSfxID].load())
	{
		mUsed[theSfxID] = ++mAccessSerial;
		mPcmBytes += chunk->alen;
	}
	return !!mSourceSounds[theSfxID];
}

intptr_t SDLSoundManager::LoadSound(const std::string& theFilename)
{
	intptr_t i;
	for (i = 0; i < MAX_SOURCE_SOUNDS; i++)
		if (mSourceFileNames[i] == theFilename)
			return i;

	for (i = MAX_SOURCE_SOUNDS-1; i >= 0; i--)
	{
#ifdef LOW_MEMORY
		if (mSourceSounds[i] == nullptr && mSourceFileNames[i].empty())
#else
		if (mSourceSounds[i] == nullptr)
#endif
		{
			if (!LoadSound(i, theFilename))
				return -1;
			else
				return i;
		}
	}

	return -1;
}

void SDLSoundManager::PreloadSound(intptr_t theSfxID)
{
	std::lock_guard<std::recursive_mutex> lock(mCacheMutex);
#ifdef LOW_MEMORY
	if (theSfxID >= 0 && theSfxID < MAX_SOURCE_SOUNDS)
	{
		if (mSourceSounds[theSfxID] == nullptr && !mSourceFileNames[theSfxID].empty())
		{
			DecodeSound(theSfxID, mSourceFileNames[theSfxID]);
		}
	}
#endif
}

void SDLSoundManager::ReleaseSound(intptr_t theSfxID)
{
	std::lock_guard<std::recursive_mutex> lock(mCacheMutex);
	if ((theSfxID < 0) || (theSfxID >= MAX_SOURCE_SOUNDS))
		return;

	if (auto* chunk = mSourceSounds[theSfxID].load())
	{
		mPcmBytes -= chunk->alen;
		Mix_FreeChunk(chunk);
		mSourceSounds[theSfxID] = nullptr;
	}
	mSourceFileNames[theSfxID] = "";
}

void SDLSoundManager::SetVolume(double theVolume)
{
	mMasterVolume = theVolume;

	for (int i = 0; i < MAX_CHANNELS; i++)
		if (mPlayingSounds[i] != nullptr)
			mPlayingSounds[i]->RehupVolume();
}

bool SDLSoundManager::SetBaseVolume(intptr_t theSfxID, double theBaseVolume)
{
	if ((theSfxID < 0) || (theSfxID >= MAX_SOURCE_SOUNDS))
		return false;

	mBaseVolumes[theSfxID] = theBaseVolume;
	return true;
}

bool SDLSoundManager::SetBasePan(intptr_t theSfxID, int theBasePan)
{
	if ((theSfxID < 0) || (theSfxID >= MAX_SOURCE_SOUNDS))
		return false;

	mBasePans[theSfxID] = theBasePan;
	return true;
}

SoundInstance* SDLSoundManager::GetSoundInstance(intptr_t theSfxID)
{
	std::lock_guard<std::recursive_mutex> lock(mCacheMutex);
	if ((theSfxID < 0) || (theSfxID >= MAX_SOURCE_SOUNDS))
		return nullptr;

	if (mSourceSounds[theSfxID] == nullptr)
	{
#ifdef LOW_MEMORY
		if (mSourceFileNames[theSfxID].empty() || !DecodeSound(theSfxID, mSourceFileNames[theSfxID]))
			return nullptr;
#else
		return nullptr;
#endif
	}

	mUsed[theSfxID] = ++mAccessSerial;
	// Concurrency limiter: prevent audio thread starvation and clipping from repetitive sound bursts
	if (mSourceSounds[theSfxID] != nullptr)
	{
		int activeCount = 0;
		for (int i = 0; i < MAX_CHANNELS; i++)
		{
			if (mPlayingSounds[i] != nullptr && !mPlayingSounds[i]->IsReleased() && mPlayingSounds[i]->mMixChunk == mSourceSounds[theSfxID])
			{
				if (mPlayingSounds[i]->IsPlaying())
				{
					activeCount++;
					if (activeCount >= 2)
						return nullptr;
				}
			}
		}
	}

	int aFreeChannel = FindFreeChannel();
	if (aFreeChannel < 0)
		return nullptr;

	if (!mPlayingSounds[aFreeChannel])
	{
		mPlayingSounds[aFreeChannel] = std::make_unique<SDLSoundInstance>(this, mSourceSounds[theSfxID], aFreeChannel);
	}
	else
	{
		mPlayingSounds[aFreeChannel]->Rebind(mSourceSounds[theSfxID], aFreeChannel);
	}

	mPlayingSounds[aFreeChannel]->SetBasePan(mBasePans[theSfxID]);
	mPlayingSounds[aFreeChannel]->SetBaseVolume(mBaseVolumes[theSfxID]);

	return mPlayingSounds[aFreeChannel].get();
}

void SDLSoundManager::ReleaseSounds()
{
	std::lock_guard<std::recursive_mutex> lock(mCacheMutex);
	for (int i = 0; i < MAX_SOURCE_SOUNDS; i++)
	{
		if (auto* chunk = mSourceSounds[i].load())
		{
			mPcmBytes -= chunk->alen;
			Mix_FreeChunk(chunk);
			mSourceSounds[i] = nullptr;
		}
		mSourceFileNames[i] = "";
	}
}

void SDLSoundManager::ReleaseChannels()
{
	for (int i = 0; i < MAX_CHANNELS; i++)
		mPlayingSounds[i].reset();
}

double SDLSoundManager::GetMasterVolume()
{
	return Mix_MasterVolume(-1) / 128.;
}

void SDLSoundManager::SetMasterVolume(double theVolume)
{
	Mix_MasterVolume((int)(theVolume * 128));
}

void SDLSoundManager::Flush()
{
#ifdef LOW_MEMORY
	if (mPcmBytes <= kPcmTarget) return;
	const Uint32 now = SDL_GetTicks();
	if (now - mLastSweep < 1000) return;
	mLastSweep = now;
	std::lock_guard<std::recursive_mutex> lock(mCacheMutex);
	ReleaseFreeChannels();
	// Keep even paused or prepared instances. Never clear a registered path.
	while (mPcmBytes > kPcmTarget)
	{
		int victim = -1;
		for (int i = 0; i < MAX_SOURCE_SOUNDS; ++i)
		{
			auto *chunk = mSourceSounds[i].load();
			if (!chunk || mSourceFileNames[i].empty() ||
			    (victim >= 0 && mUsed[i] >= mUsed[victim])) continue;
			bool pinned = false;
			for (const auto &instance : mPlayingSounds)
				if (instance && instance->mMixChunk == chunk) { pinned = true; break; }
			if (!pinned) victim = i;
		}
		if (victim < 0) break;
		auto *chunk = mSourceSounds[victim].exchange(nullptr);
		mPcmBytes -= chunk->alen;
		Mix_FreeChunk(chunk);
	}
#endif
}

void SDLSoundManager::StopAllSounds()
{
	for (int i = 0; i < MAX_CHANNELS; i++)
	{
		if (mPlayingSounds[i] != nullptr)
		{
			bool isAutoRelease = mPlayingSounds[i]->mAutoRelease;
			mPlayingSounds[i]->Stop();
			mPlayingSounds[i]->mAutoRelease = isAutoRelease;
		}
	}
}

intptr_t SDLSoundManager::GetFreeSoundId()
{
	for (intptr_t i=0; i<MAX_SOURCE_SOUNDS; i++)
	{
#ifdef LOW_MEMORY
		if (mSourceSounds[i]==nullptr && mSourceFileNames[i].empty())
#else
		if (mSourceSounds[i]==nullptr)
#endif
			return i;
	}

	return -1;
}

int SDLSoundManager::GetNumSounds()
{
	int aCount = 0;
	for (int i=0; i<MAX_SOURCE_SOUNDS; i++)
	{
		if (mSourceSounds[i]!=nullptr)
			aCount++;
	}

	return aCount;
}

int SDLSoundManager::FindFreeChannel()
{
	uint64_t aTick = SDL_GetTicks();
	if (aTick-mLastReleaseTick > 1000)
	{
		ReleaseFreeChannels();
		mLastReleaseTick = aTick;
	}

	for (int i = 0; i < MAX_CHANNELS; i++)
	{
		if (mPlayingSounds[i] == nullptr)
			return i;

		if (mPlayingSounds[i]->IsReleased())
		{
			mPlayingSounds[i].reset();
			return i;
		}
	}

	return -1;
}

void SDLSoundManager::ReleaseFreeChannels()
{
	for (int i = 0; i < MAX_CHANNELS; i++)
	{
		if (mPlayingSounds[i] != nullptr && mPlayingSounds[i]->IsReleased())
			mPlayingSounds[i].reset();
	}
}
