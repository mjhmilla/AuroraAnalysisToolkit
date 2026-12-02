function dataLayout =getDataLayout610A(experimentJson, trialData)

dataLayout.ch.sample=nan;
dataLayout.ch.length=nan;
dataLayout.ch.force=nan;
dataLayout.ch.voltage=nan;
dataLayout.ch.current=nan;
dataLayout.ch.signal=nan;

dataLayout.unit.sample=nan;
dataLayout.unit.length=nan;
dataLayout.unit.force=nan;
dataLayout.unit.voltage=nan;
dataLayout.unit.current=nan;
dataLayout.unit.signal=nan;

dataLayout.scale.sample=nan;
dataLayout.scale.length=nan;
dataLayout.scale.force=nan;
dataLayout.scale.voltage=nan;
dataLayout.scale.current=nan;
dataLayout.scale.signal=nan;


dataList = [{'Sample'},{'Length'},{'Force'},...
  {'Stimulation Voltage'},{'Stimulation Current'},{'Stimulation Signal'}];

for idxD=1:1:length(experimentJson.data)
  assert(strcmp(experimentJson.data(idxD).name,dataList{idxD})==1,...
          'Error: data layout has changed');
end

for idxC = 1:1:length(trialData.data.columnNames)
  for idxD = 1:1:length(experimentJson.data)
    if(strcmp(trialData.data.columnNames{idxC},...
              experimentJson.data(idxD).channel))
      for idxL=1:1:length(dataList)
        if(strcmp(experimentJson.data(idxD).name,dataList{idxL}))
          switch idxL
            case 1
              dataLayout.ch.sample=experimentJson.data(idxD).channel;
              dataLayout.unit.sample=experimentJson.data(idxD).unit;
              dataLayout.scale.sample=experimentJson.data(idxD).scale_units_per_V;
            case 2
              dataLayout.ch.length=experimentJson.data(idxD).channel;
              dataLayout.unit.length=experimentJson.data(idxD).unit;
              dataLayout.scale.length=experimentJson.data(idxD).scale_units_per_V;
            case 3
              dataLayout.ch.force=experimentJson.data(idxD).channel;
              dataLayout.unit.force=experimentJson.data(idxD).unit;
              dataLayout.scale.force=experimentJson.data(idxD).scale_units_per_V;
            case 4
              dataLayout.ch.voltage=experimentJson.data(idxD).channel;
              dataLayout.unit.voltage=experimentJson.data(idxD).unit;
              dataLayout.scale.voltage=experimentJson.data(idxD).scale_units_per_V;
            case 5
              dataLayout.ch.current=experimentJson.data(idxD).channel;
              dataLayout.unit.current=experimentJson.data(idxD).unit;
              dataLayout.scale.current=experimentJson.data(idxD).scale_units_per_V;
            case 6
              dataLayout.ch.signal=experimentJson.data(idxD).channel;
              dataLayout.unit.signal=experimentJson.data(idxD).unit;
              dataLayout.scale.signal=experimentJson.data(idxD).scale_units_per_V;
            otherwise
              assert(0,'Error: unexpected data layout');
          end
        end
      end      
    end
  end
end