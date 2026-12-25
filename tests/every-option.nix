{
  enable = true;
  device = "FIXTURE";
  profile = "Streaming";
  micProfile = "Studio Mic";
  volumes = {
    mic = 100;
    line-in = 40;
    headphones = 85;
  };
  faders = {
    a = "mic";
    b = "music";
    c = "chat";
    d = "system";
  };
  faderMuteBehaviour = {
    a = "all";
    b = "to-stream2";
  };
  faderMuteState = {
    a = "unmuted";
    c = "muted-to-all";
  };
  scribbles.a = {
    icon = "microphone.png";
    text = "Mic";
    number = "1";
    invert = true;
  };
  routing = {
    microphone = {
      headphones = true;
      stream-mix2 = false;
    };
    line-in.broadcast-mix = true;
  };
  microphone = {
    dynamicGain = 40;
    condenserGain = 30;
    jackGain = 20;
    deEss = 10;
    monitorWithFx = true;
    gate = {
      threshold = -30;
      attenuation = 100;
      attack = "gate10ms";
      release = "gate200ms";
      active = true;
    };
    compressor = {
      threshold = -20;
      ratio = "ratio3-2";
      attack = "comp2ms";
      release = "comp100ms";
      makeUp = 5;
    };
    equaliser.equalizer31-hz = {
      frequency = 31.5;
      gain = -2;
    };
    equaliserMini.equalizer90-hz = {
      frequency = 90.0;
      gain = 3;
    };
  };
  submix = {
    enabled = true;
    volumes = {
      mic = 100;
      chat = 75;
    };
    linked = {
      mic = true;
      chat = false;
    };
    outputMix = {
      headphones = "a";
      stream-mix2 = "b";
    };
    monitorMix = "headphones";
  };
  effects = {
    enabled = true;
    activePreset = "preset1";
    loadPreset = "Warm Room";
    renameActivePreset = "My Room";
    saveActivePreset = true;
    reverb = {
      style = "library";
      amount = 20;
      decay = 1500;
      earlyLevel = -5;
      tailLevel = -5;
      preDelay = 10;
      lowColour = -10;
      highColour = -10;
      highFactor = -5;
      diffuse = -10;
      modSpeed = -5;
      modDepth = -5;
    };
    echo = {
      style = "classic-slap";
      amount = 15;
      feedback = 30;
      tempo = 120;
      delayLeft = 250;
      delayRight = 300;
      feedbackXFBLtoR = 10;
      feedbackXFBRtoL = 10;
    };
    pitch = {
      style = "narrow";
      amount = -6;
      character = 50;
    };
    gender = {
      style = "medium";
      amount = -3;
    };
    megaphone = {
      style = "megaphone";
      amount = 40;
      postGain = -4;
      enabled = true;
    };
    robot = {
      style = "robot1";
      ranges.low = {
        gain = -4;
        frequency = 40;
        bandwidth = 20;
      };
      waveform = 1;
      pulseWidth = 50;
      threshold = -20;
      dryMix = -6;
      enabled = true;
    };
    hardTune = {
      style = "natural";
      amount = 50;
      rate = 30;
      window = 150;
      source = "music";
      enabled = true;
    };
  };
  sampler.SamplerA.TopLeft = {
    files = [ "Air Horn.wav" ];
    playbackMode = "PlayNext";
    playbackOrder = "Sequential";
    sampleSettings = [
      {
        startPercent = 10.0;
        stopPercent = 90.0;
      }
    ];
    removeByIndex = [ 1 ];
  };
  coughButton = {
    isHold = true;
    muteBehaviour = "to-streams";
    muteState = "unmuted";
  };
  bleepVolume = 50;
  settings = {
    muteHoldDuration = 500;
    samplePreRecordBuffer = 2000;
    monitorWithFx = true;
    deafenOnChatMute = true;
    lockFaders = true;
  };
  lighting = {
    global = "00FFFF";
    animation = {
      mode = "retro-rainbow";
      mod1 = 100;
      mod2 = 50;
      waterfall = "down";
    };
    fadersAll = {
      display = "gradient";
      top = "00FFFF";
      bottom = "000000";
    };
    faders.a = {
      top = "FF0000";
      bottom = "000000";
      display = "two-colour";
    };
    buttons.cough = {
      colour = "FF0000";
      colour2 = "00FF00";
      offStyle = "dimmed";
    };
    buttonGroups.fader-mute = {
      colour = "FF0000";
      colour2 = "00FF00";
      offStyle = "colour2";
    };
    simple.accent = "00FFFF";
    encoders.reverb = {
      colour1 = "000000";
      colour2 = "00FFFF";
      colour3 = "FFFFFF";
    };
  };
  extraCommands = [ "goxlr-client effects reverb style library" ];
  powerActions = {
    shutdown = {
      profile = "Sleep";
      micProfile = "Studio Mic";
      loadColours = "Dark";
    };
    sleep = {
      profile = "Sleep";
      micProfile = "Studio Mic";
      loadColours = "Dark";
    };
    wake = {
      reloadSettings = true;
      profile = "Streaming";
      micProfile = "Studio Mic";
      loadColours = "Streaming";
    };
  };
}
