// PS Vita: AudioBackend sin SDL. Fase 1b: silencioso (descarta el audio y solo guarda ganancia/mute).
// Pendiente (fase 2): sceAudioOutOpenPort/sceAudioOutOutput en un hilo de salida, como en Strikers
// (np_vita_audio.cpp), y reproducir el buffer que llega por PushSamplesLE16/PushWiiAiSamplesBE16.
#if defined(__vita__)

#include "audio_backend.h"

AudioBackend& AudioBackend::Instance()
{
    static AudioBackend instance;
    return instance;
}

bool AudioBackend::Init(uint32_t sampleRate, uint32_t channels)
{
    std::lock_guard<std::mutex> lock(m_mutex);
    m_sampleRate = sampleRate;
    m_channels = channels;
    m_initialized = true;
    return true;
}

void AudioBackend::Shutdown()
{
    std::lock_guard<std::mutex> lock(m_mutex);
    m_initialized = false;
}

bool AudioBackend::PushWiiAiSamplesBE16(const uint8_t*, size_t)
{
    std::lock_guard<std::mutex> lock(m_mutex);
    return m_initialized;
}

bool AudioBackend::PushSamplesLE16(const int16_t*, size_t)
{
    std::lock_guard<std::mutex> lock(m_mutex);
    return m_initialized;
}

void AudioBackend::SetMasterVolume(float volume)
{
    std::lock_guard<std::mutex> lock(m_mutex);
    m_masterVolume = volume;
}

void AudioBackend::SetMuted(bool muted)
{
    std::lock_guard<std::mutex> lock(m_mutex);
    m_muted = muted;
}

bool AudioBackend::EnsureInitializedLocked(uint32_t, uint32_t) { return m_initialized; }
bool AudioBackend::QueueHasCapacityLocked(int) { return true; }
uint32_t AudioBackend::QueueLimitBytesLocked() const { return 0; }
float AudioBackend::EffectiveGainLocked() const { return m_muted ? 0.0f : m_masterVolume; }
void AudioBackend::ApplyGainLocked() {}

#endif  // defined(__vita__)
