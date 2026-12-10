function success = plotExperimentOverview610A( ...
                    experimentToProcess, projectFolders,verbose)

disp('----------------------------------------');
disp('plotExperimentOverview610A');
disp('----------------------------------------');

success=0;

dataFolder        = fullfile(projectFolders.data610A,experimentToProcess);
fileNameJson      = fullfile(dataFolder,...
                             [experimentToProcess,'.json']);
experimentJsonStr = fileread(fileNameJson); 
experimentJson    = jsondecode(experimentJsonStr);

outputPlotFolder = fullfile(projectFolders.output610A_plots,experimentToProcess);
if(~exist(outputPlotFolder,'dir'))
  mkdir(outputPlotFolder);
end

%Count the number of trials
%Count the number of sequences


trialSet  =[];
seqSet    =[];

for i=1:1:length(experimentJson.measurements)
  if(contains(experimentJson.measurements{i},'.seq.json'))
    seqSet = [seqSet,experimentJson.measurements(i)];
  end
  if(~contains(experimentJson.measurements{i},'.seq.json') ...
       && contains(experimentJson.measurements{i},'.json'))
    trialSet = [trialSet,experimentJson.measurements(i)];
  end    
end

cs=getPaulTolColourSchemes('vibrant');

%%
% Plot the trials from each sequence
%%

for idxSeq = 1:1:length(seqSet)

  seqNameNoExt = strrep(seqSet{idxSeq},'.json','');
  fprintf('\nSequence: %s\n',seqNameNoExt);  

  sequenceFileName = fullfile(dataFolder,seqSet{idxSeq});
  sequenceJsonStr = fileread(sequenceFileName);
  sequenceJson = jsondecode(sequenceJsonStr);

  nSeqFiles=length(sequenceJson.sequence.data.files);

  numberOfHorizontalPlotColumns = 3;
  numberOfVerticalPlotRows      = ceil(nSeqFiles/3);
  plotWidth                     = ones(1,numberOfHorizontalPlotColumns).*6;
  plotHeight                    = ones(numberOfVerticalPlotRows,1).*6;
  plotHorizLeftPageMarginCm     = 3;
  plotHorizMarginCm             = 2;
  plotVertMarginCm              = 2;
  baseFontSize                  = 8;
  
  [subPlotPanelSeq,subPlotSettingsSeq]  = ...
    plotConfigAdvanced(numberOfHorizontalPlotColumns, ...
                      numberOfVerticalPlotRows,...
                      plotWidth,...
                      plotHeight,...
                      plotHorizLeftPageMarginCm,...
                      plotHorizMarginCm,...
                      plotVertMarginCm,...
                      baseFontSize);

  figSeq=figure;

  trialDataFolder = dataFolder;
  for i=1:1:length(sequenceJson.sequence.data.folder)
    trialDataFolder = fullfile(trialDataFolder,...
                    sequenceJson.sequence.data.folder{i});
  end

  for idxT=1:1:nSeqFiles
    
    %
    % Fetch the trial data
    %
    trialName       = sequenceJson.sequence.data.files{idxT};
    idP = strfind(trialName,'.');
    trialNameNoExt  = trialName(1,1:(idP-1));
    disp([' ',trialNameNoExt]);

    fileNameTrial = fullfile(trialDataFolder,trialName);

    flag_readProtocolArray=1;  
    trialData = readAuroraData610A(fileNameTrial,flag_readProtocolArray);
  
    dl = getDataLayout610A(experimentJson, trialData);
    
    timeVec= trialData.data.(dl.ch.sample).Values ./ trialData.Sample_Frequency_Hz;
  
  
    lengthBounds = [min(trialData.data.(dl.ch.length).Values),...
                   max(trialData.data.(dl.ch.length).Values)];
  
    forceBounds = [min(trialData.data.(dl.ch.force).Values),...
                   max(trialData.data.(dl.ch.force).Values)];  
  
    plotBounds = [min([lengthBounds,forceBounds]),...
                  max([lengthBounds,forceBounds])];
  
    %
    % Suplot index
    %
    idxCol = idxT ...
      -floor(idxT/numberOfHorizontalPlotColumns)*numberOfHorizontalPlotColumns;
    if(idxCol==0)
      idxCol=numberOfHorizontalPlotColumns;
    end
    idxRow =  ceil(idxT/numberOfHorizontalPlotColumns);    
    subplot('Position',reshape(subPlotPanelSeq(idxRow,idxCol,:),1,4));    

    %Plot lengths
    yyaxis left;

    if(max(abs(trialData.data.(dl.ch.current).Values))>0.01)
      plot(timeVec,trialData.data.(dl.ch.current).Values,...
        '-','Color',cs.red.*0.5+[1,1,1].*0.5,'DisplayName','Current');
      hold on;
      plot([timeVec(1),timeVec(1)+0.05*(timeVec(end)-timeVec(1))],[1,1],...
        '-','Color',[1,1,1],'LineWidth',2);
      hold on;
      plot([timeVec(1),timeVec(1)+0.05*(timeVec(end)-timeVec(1))],[1,1],...
        '-','Color',cs.red,'LineWidth',1);
      hold on;
      plot([1,1].*(timeVec(1)+0.025*(timeVec(end)-timeVec(1))),...
           [0,1],...
        '-','Color',[1,1,1],'LineWidth',2);
      hold on;
      plot([timeVec(1),timeVec(1)+0.05*(timeVec(end)-timeVec(1))],[1,1],...
        '-','Color',cs.red,'LineWidth',1);
      hold on;
      plot([1,1].*(timeVec(1)+0.025*(timeVec(end)-timeVec(1))),...
           [0,1],...
        '-','Color',cs.red,'LineWidth',1);
      hold on;      
      text(timeVec(1),1,'1.0 Amp','FontSize',8,...
        'HorizontalAlignment','left',...
        'VerticalAlignment','bottom');
      hold on;
    end

    plot(timeVec,trialData.data.(dl.ch.length).Values,...
      '-','Color',[0,0,0],'DisplayName','Length');
    hold on;
    ylim(plotBounds);
    xlabel('Time (s)');
    ylabel(sprintf('Length (%s)',dl.unit.length));

    %Plot forces
    yyaxis right;
  
    
      plot(timeVec,trialData.data.(dl.ch.force).Values,...
        '-','Color',cs.blue,'DisplayName','Force');
      hold on;
  
      ylabel(sprintf('Force (%s)',dl.unit.force));
      ylim(plotBounds);
  
    ax=gca;
    ax.YAxis(1).Color=[0,0,0];
    ax.YAxis(2).Color=cs.blue;
    
    box off;
  
    titleName=strrep(trialNameNoExt,'_',' ');  
    title(titleName);

  end

  %Add scaled versions of the stimulation voltage
  figSeq = configPlotExporter(figSeq,...
                  subPlotSettingsSeq.pageWidthCm,...
                  subPlotSettingsSeq.pageHeightCm);
  
  figure(figSeq);
  print('-dpdf',fullfile(outputPlotFolder,[seqNameNoExt,'.pdf'])); 
  saveas(figSeq,fullfile(outputPlotFolder,[seqNameNoExt,'.fig']),'fig');
  close(figSeq);

  here=1;

  
end

%%
% Plot the individual trials
%%

numberOfHorizontalPlotColumns = 3;
numberOfVerticalPlotRows      = ceil(length(trialSet)/3);
plotWidth                     = ones(1,numberOfHorizontalPlotColumns).*6;
plotHeight                    = ones(numberOfVerticalPlotRows,1).*6;
plotHorizLeftPageMarginCm     = 3;
plotHorizMarginCm             = 2;
plotVertMarginCm              = 2;
baseFontSize                  = 8;

[subPlotPanelTrial,subPlotSettingsTrial]  = ...
  plotConfigAdvanced(numberOfHorizontalPlotColumns, ...
                    numberOfVerticalPlotRows,...
                    plotWidth,...
                    plotHeight,...
                    plotHorizLeftPageMarginCm,...
                    plotHorizMarginCm,...
                    plotVertMarginCm,...
                    baseFontSize);



fprintf('\nIndividual Trials\n');
figTrial=figure;

for idxT=1:1:length(trialSet)

  idxCol = idxT - floor(idxT/numberOfHorizontalPlotColumns)*numberOfHorizontalPlotColumns;
  if(idxCol==0)
    idxCol=numberOfHorizontalPlotColumns;
  end
  idxRow =  ceil(idxT/numberOfHorizontalPlotColumns);

  trialName = trialSet{idxT};
  trialName = strrep(trialName,'.json','');  
  disp([' ',trialName]);

  fileNameTrial = fullfile(projectFolders.data610A,...
                           experimentToProcess,'data',[trialName,'.ddf']);
  flag_readProtocolArray=1;

  trialData = readAuroraData610A(fileNameTrial,flag_readProtocolArray);

  dl = getDataLayout610A(experimentJson, trialData);
  
  timeVec= trialData.data.(dl.ch.sample).Values ./ trialData.Sample_Frequency_Hz;


  lengthBounds = [min(trialData.data.(dl.ch.length).Values),...
                 max(trialData.data.(dl.ch.length).Values)];

  forceBounds = [min(trialData.data.(dl.ch.force).Values),...
                 max(trialData.data.(dl.ch.force).Values)];  

  plotBounds = [min([lengthBounds,forceBounds]),...
                max([lengthBounds,forceBounds])];

  subplot('Position',reshape(subPlotPanelTrial(idxRow,idxCol,:),1,4));

    %Plot lengths
    yyaxis left;

      if(max(abs(trialData.data.(dl.ch.current).Values))>0.01)
        plot(timeVec,trialData.data.(dl.ch.current).Values,...
          '-','Color',cs.red.*0.5+[1,1,1].*0.5,'DisplayName','Current');
        hold on;
        plot([timeVec(1),timeVec(1)+0.05*(timeVec(end)-timeVec(1))],[1,1],...
          '-','Color',[1,1,1],'LineWidth',2);
        hold on;
        plot([timeVec(1),timeVec(1)+0.05*(timeVec(end)-timeVec(1))],[1,1],...
          '-','Color',cs.red,'LineWidth',1);
        hold on;
        plot([1,1].*(timeVec(1)+0.025*(timeVec(end)-timeVec(1))),...
             [0,1],...
          '-','Color',[1,1,1],'LineWidth',2);
        hold on;
        plot([timeVec(1),timeVec(1)+0.05*(timeVec(end)-timeVec(1))],[1,1],...
          '-','Color',cs.red,'LineWidth',1);
        hold on;
        plot([1,1].*(timeVec(1)+0.025*(timeVec(end)-timeVec(1))),...
             [0,1],...
          '-','Color',cs.red,'LineWidth',1);
        hold on;      
        text(timeVec(1),1,'1.0 Amp','FontSize',8,...
          'HorizontalAlignment','left',...
          'VerticalAlignment','bottom');
        hold on;
      end

      plot(timeVec,trialData.data.(dl.ch.length).Values,...
        '-','Color',[0,0,0],'DisplayName','Length');
      hold on;
      ylim(plotBounds);
      xlabel('Time (s)');
      ylabel(sprintf('Length (%s)',dl.unit.length));
    %Plot forces
    yyaxis right;

    
      plot(timeVec,trialData.data.(dl.ch.force).Values,...
        '-','Color',cs.blue,'DisplayName','Force');
      hold on;

      ylabel(sprintf('Force (%s)',dl.unit.force));
      ylim(plotBounds);

  ax=gca;
  ax.YAxis(1).Color=[0,0,0];
  ax.YAxis(2).Color=cs.blue;
  
  box off;

  titleName=strrep(trialName,'_',' ');  
  title(titleName);

end

%Add scaled versions of the stimulation voltage
figTrial = configPlotExporter(figTrial,...
                subPlotSettingsTrial.pageWidthCm,...
                subPlotSettingsTrial.pageHeightCm);

figure(figTrial);
print('-dpdf',fullfile(outputPlotFolder,[trialName,'.pdf']));     
saveas(figTrial,fullfile(outputPlotFolder,[trialName,'.fig']),'fig');
close(figTrial);


success=1;