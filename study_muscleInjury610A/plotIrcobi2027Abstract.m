function [figH,plotSettings] = plotIrcobi2027Abstract(...
                              figH,...
                              plotSettings,...
                              experimentToProcess,...
                              projectFolders)

%assert(length(experimentToProcess)==1, ...
%  'Error: function coded only to show example data from 1 experiment');
disp(experimentToProcess);

dataFolder = fullfile(projectFolders.data610A,experimentToProcess);

fileNameJson      = fullfile(dataFolder,...
                             [experimentToProcess,'.json']);
experimentJsonStr = fileread(fileNameJson); 
experimentJson    = jsondecode(experimentJsonStr);

dataInfo = getDataColumnLabelsSettings(experimentJson);

if(isempty(figH))
  figH=figure;
  numberOfHorizontalPlotColumns = 3;
  numberOfVerticalPlotRows      = 2;
  plotWidth                     = ones(1,numberOfHorizontalPlotColumns).*4;
  plotHeight                    = ones(numberOfVerticalPlotRows,1).*4;
  plotHorizLeftPageMarginCm     = 3;
  plotHorizMarginCm             = 2;
  plotVertMarginCm              = 2;
  baseFontSize                  = 8;
  
  [subPlotPanel,subPlotSettings]  = ...
    plotConfigAdvanced(numberOfHorizontalPlotColumns, ...
                      numberOfVerticalPlotRows,...
                      plotWidth,...
                      plotHeight,...
                      plotHorizLeftPageMarginCm,...
                      plotHorizMarginCm,...
                      plotVertMarginCm,...
                      baseFontSize);

  subPlotPanel(1,1,1:2)=subPlotPanel(2,1,1:2);
  subPlotPanel(1,1,4)  = subPlotPanel(1,1,4)+subPlotPanel(2,1,4)...
                         +subPlotSettings.plotVerticalMargin;
  
  subPlotPanel(1,2,1:2)=subPlotPanel(2,2,1:2);
  subPlotPanel(1,2,4)  = subPlotPanel(1,2,4)+subPlotPanel(2,2,4)...
                         +subPlotSettings.plotVerticalMargin;

  figure(figH);
  subplot('Position',reshape(subPlotPanel(1,1,:),1,4));
  subplot('Position',reshape(subPlotPanel(1,2,:),1,4));
  subplot('Position',reshape(subPlotPanel(1,3,:),1,4));
  subplot('Position',reshape(subPlotPanel(2,3,:),1,4));

  plotSettings.position  = subPlotPanel;
  plotSettings.settings = subPlotSettings;
end



nData=1+2+2;
xyGroup(nData)=struct('row',nan,'col',nan,'sequenceName','','trialName','',...
                  'x','','xTicks',[],'xLim',[],'xLabel','','xData',[],...
                  'left',[],'right',[],...
                  'title',[]);

for i=1:1:nData
  xyGroup(i)=struct('row',nan,'col',nan,'sequenceName','','trialName','',...
                'x','','xTicks',[],'xLim',[],'xLabel','','xData',[],...
                'left',[],'right',[],...
                'title',[]);

  xyGroup(i).left  = ...
    struct('y','','yTicks',[],'yLim',[],'yLabel','',...
           'lineColor',[],'legend','');

  xyGroup(i).right = ...
    struct('y','','yTicks',[],'yLim',[],'yLabel','',...
           'lineColor',[],'legend','');    
end


idx=1;
xyGroup(idx).row=1;
xyGroup(idx).col=1;
xyGroup(idx).sequenceName='';
xyGroup(idx).trialName ='';
xyGroup(idx).x='';
xyGroup(idx).xlabel='';
xyGroup(idx).xTicks = [];
xyGroup(idx).xLim   = [];
xyGroup(idx).title = 'A. Experimental setup';

idx=idx+1;
xyGroup(idx).row=1;
xyGroup(idx).col=2;
xyGroup(idx).sequenceName='02_0_rampInjury_20261202.seq.json';
xyGroup(idx).trialName ='02_15_activeRamp_900mm_20261202';
xyGroup(idx).x='Time';
xyGroup(idx).xlabel='Time (s)';
xyGroup(idx).xTicks = [];
xyGroup(idx).xLim   = [];
xyGroup(idx).title = 'B. ';
xyGroup(idx).left.y='length';



for idx=1:1:nData
  row=xyGroup(idx).row;
  col=xyGroup(idx).col;  
  subplot('Position',reshape(subPlotPanel(row,col,:),1,4));
  
  if(isempty(xyGroup(idx).sequenceName) && isempty(xyGroup(idx).trialName))
    if(~isempty(xyGroup(idx).title))
      title(xyGroup(idx).title);
    end
  end

  if(~isempty(xyGroup(idx).sequenceName) && ~isempty(xyGroup(idx).trialName))

    sequenceFileName = fullfile(dataFolder,xyGroup(idx).sequenceName);
    sequenceJsonStr = fileread(sequenceFileName);
    sequenceJson = jsondecode(sequenceJsonStr);

    % Folders
    trialDataFolder = dataFolder;
    metaDataFolder  = dataFolder;
    for i=1:1:length(sequenceJson.sequence.data.folder)
      trialDataFolder = fullfile(trialDataFolder,...
                      sequenceJson.sequence.data.folder{i});
    end
    for i=1:1:length(sequenceJson.sequence.meta_data.folder)
      metaDataFolder = fullfile(metaDataFolder,...
                      sequenceJson.sequence.meta_data.folder{i});
    end
    
    % File check
    idxT=nan;
    for i=1:1:length(sequenceJson.meta_data.files)
      if(contains(sequenceJson.meta_data.files{i},xyGroup(idx).trialName))
        idxT=i;
        assert(sequenceJson.data.files{i},xyGroup(idx).trialName,...
          'Error: metadata and data file names do not match');
      end
    end
    assert(~isnan(idxT),['Error: could not find ', xyGroup(idx).trialName]);  
    disp([xyGroup(idx).sequenceName,': ',xyGroup(idx).trialName]);

    %Load file data
    fileNameTrial = fullfile(trialDataFolder,...
                             sequenceJson.sequence.data.files{idxT});
    flag_readProtocolArray=1;  
    trialData = readAuroraData610A(fileNameTrial,flag_readProtocolArray);
      
    %Load the meta data
    fileNameJson = fullfile(metaDataFolder,...
                            sequenceJson.meta_data.files{idxT});
    trialJsonStr = fileread(fileNameJson); 
    trialJson    = jsondecode(trialJsonStr);

    here=1;


  end
  

end
