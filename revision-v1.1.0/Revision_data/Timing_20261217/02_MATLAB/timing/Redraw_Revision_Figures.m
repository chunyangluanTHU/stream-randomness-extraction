function Redraw_Revision_Figures
% Format the recorded measurements for the Physical Review page size.
% APS Style Guide (November 2026), Sec. II U: lettering >= 2 mm,
% data markers >= 1 mm, line width >= 0.5 pt, accessible line/marker keys.
% Boxed axes and inward ticks below are consistent design choices,
% not a claim that APS mandates a particular tick direction or box style.
% Quartiles use linear interpolation at ranks 1+(N-1)*p (p=.25,.75).
here = fileparts(mfilename('fullpath'));
dataDir = fullfile(here, '..', '..', '03_Data', 'timing');
figDir = fullfile(here, '..', '..', '05_Figures');
if ~exist(figDir, 'dir')
    mkdir(figDir);
end
B = load(fullfile(dataDir, 'Block_Runtime_3Algo_alpha_rawdata.mat'));
S = load(fullfile(dataDir, 'Stream_Runtime_3Algo_alpha_rawdata.mat'));
assert(isequal(B.nList, S.nList) && isequal(B.alphaList, S.alphaList));
assert(B.Nrep == 100 && S.Nrep == 100);
assert(max(abs(S.Ttotal_samples(:)-S.Tmask_samples(:)-S.Txor_samples(:))) < 1e-12);

families = {'Toeplitz', 'Circulant', 'Modified Toeplitz'};
stages = {'Block', 'Stream total', 'Mask preparation', 'Online read + XOR'};
samples = {B.T_samples, S.Ttotal_samples, S.Tmask_samples, S.Txor_samples};
savedMedians = {B.T_median, S.Ttotal_median, S.Tmask_median, S.Txor_median};
colors = [0.15 0.15 0.15; 0 0.447 0.698; 0.82 0.322 0; 0 0.515 0.368];
styles = {'-', '--', ':', '-.'};
markers = {'o', 's', 'd', '^'};
nSizes = numel(B.nList);
assert(isequal(B.nList,sort([2.^(9:21),1250158])));
rows = cell(24*nSizes, 9);
rawRows = cell(2400*nSizes, 6);
stats = zeros(2, nSizes, 3, 4, 3);
ir = 0;
is = 0;
for ia = 1:2
    for in = 1:nSizes
        for alg = 1:3
            for stage = 1:4
                values = squeeze(samples{stage}(ia,in,alg,:));
                ordered = sort(values);
                q = interp1(1:numel(values), ordered, [25.75 50.5 75.25]);
                assert(abs(q(2)-savedMedians{stage}(ia,in,alg)) < 1e-12);
                stats(ia,in,alg,stage,:) = q;
                ir = ir + 1;
                rows(ir,:) = {B.alphaList(ia), B.nList(in), families{alg}, ...
                    stages{stage}, 100, q(2), q(1), q(3), 'seconds'};
                for rep = 1:100
                    is = is + 1;
                    rawRows(is,:) = {B.alphaList(ia), B.nList(in), ...
                        families{alg}, stages{stage}, rep, values(rep)};
                end
            end
        end
    end
end
writetable(cell2table(rows, 'VariableNames', ...
    {'alpha_raw','n_raw','family','stage','repetitions','median','q25','q75','unit'}), ...
    fullfile(dataDir, 'Publication_figure_statistics.csv'));
writetable(cell2table(rawRows, 'VariableNames', ...
    {'alpha_raw','n_raw','family','stage','repetition','time_seconds'}), ...
    fullfile(dataDir, 'Publication_figure_samples.csv'));

lower = stats(:,:,:,:,1) * 1e6;
upper = stats(:,:,:,:,3) * 1e6;
limits = [min(lower(:))*.64 max(upper(:))*1.46];
majorX = 2.^(9:3:21);
minorX = setdiff(2.^(9:21),majorX);
labelsX = arrayfun(@(e) sprintf('2^{%d}',e),9:3:21,'UniformOutput',false);
yticksCommon = 10.^(ceil(log10(limits(1))):floor(log10(limits(2))));
yminorCommon = reshape((2:9)' * 10.^(floor(log10(limits(1))):ceil(log10(limits(2)))),1,[]);
yminorCommon = yminorCommon(yminorCommon > limits(1) & yminorCommon < limits(2));
labelsY = arrayfun(@(e) sprintf('10^{%d}',round(log10(e))),yticksCommon,'UniformOutput',false);
checkedPoints = 0;
for ia = 1:2
    fig = figure('Visible','off','Color','w','Units','inches', ...
        'Position',[0.5 0.5 7.03 3.12],'Renderer','painters', ...
        'PaperUnits','inches','PaperPosition',[0 0 7.03 3.12], ...
        'PaperSize',[7.03 3.12]);
    axesHandles = gobjects(3,1);
    seriesHandles = gobjects(3,4);
    for alg = 1:3
        ax = axes(fig,'Position',[.099+(alg-1)*.306 .195 .267 .574]);
        axesHandles(alg) = ax;
        hold(ax,'on');
        set(ax,'XScale','log','YScale','log','XLim',2.^[8.53 21.46], ...
            'YLim',limits,'XTick',majorX, ...
            'XTickLabel',labelsX, ...
            'YTick',yticksCommon,'YTickLabel',labelsY, ...
            'FontName','Arial','FontSize',9.0,'FontUnits','points', ...
            'TickLabelInterpreter','tex','TickDir','in','TickLength',[.03 .03], ...
            'LineWidth',.75,'XColor','k','YColor','k','Layer','top', ...
            'Box','off','XAxisLocation','bottom','YAxisLocation','left', ...
            'XGrid','off','YGrid','off', ...
            'XMinorTick','on','YMinorTick','on','XMinorGrid','off','YMinorGrid','off');
        ax.XAxis.MinorTickValues = minorX;
        ax.YAxis.MinorTickValues = yminorCommon;
        if alg > 1
            ax.YTickLabel = {};
        end
        % Matched raw input length used in the statistical tests.
        line(ax,[1250158 1250158],limits,'Color',[.67 .67 .67], ...
            'LineWidth',.6,'HandleVisibility','off','Tag','NIST_input_length');
        markerSize = [5.1 4.3 3.8 4.4];
        for stage = 1:4
            q25 = squeeze(stats(ia,:,alg,stage,1))*1e6;
            med = squeeze(stats(ia,:,alg,stage,2))*1e6;
            q75 = squeeze(stats(ia,:,alg,stage,3))*1e6;
            h = errorbar(ax,B.nList,med,med-q25,q75-med, ...
                'LineStyle',styles{stage},'Color',colors(stage,:), ...
                'Marker',markers{stage},'MarkerSize',markerSize(stage), ...
                'MarkerFaceColor','none','LineWidth',.9,'CapSize',3.5, ...
                'DisplayName',stages{stage});
            h.Tag = sprintf('alpha%d_alg%d_stage%d',round(100*B.alphaList(ia)),alg,stage);
            seriesHandles(alg,stage) = h;
            assert(isequal(h.XData(:),B.nList(:)));
            assert(max(abs(h.YData(:)-med(:))) < 1e-9);
            checkedPoints = checkedPoints + numel(med);
        end
        title(ax,sprintf('(%c) %s',char('a'+alg-1),families{alg}), ...
            'FontName','Arial','FontSize',9.5,'FontWeight','bold');
        % Complete the frame without MATLAB's mirrored top/right ticks.
        line(ax,[ax.XLim(1) ax.XLim(2) ax.XLim(2)], ...
            [ax.YLim(2) ax.YLim(2) ax.YLim(1)], ...
            'Color','k','LineWidth',ax.LineWidth,'Clipping','off', ...
            'HandleVisibility','off','Tag','plain_top_right_frame');
        assert(strcmp(ax.Box,'off') && strcmp(ax.TickDir,'in'));
        assert(strcmp(ax.XAxisLocation,'bottom') && strcmp(ax.YAxisLocation,'left'));
        assert(ax.LineWidth >= .5 && ax.FontSize >= 9);
    end
    annotation(fig,'textbox',[.085 .015 .88 .075], ...
        'String','Raw input length {\it n}_{raw} (bits)', ...
        'Interpreter','tex','FontName','Arial','FontSize',10, ...
        'HorizontalAlignment','center','VerticalAlignment','middle','EdgeColor','none');
    ylabel(axesHandles(1),'Time per block (\mus)','FontSize',10);
    leg = legend(axesHandles(1),seriesHandles(1,:),stages, ...
        'Orientation','horizontal','NumColumns',4,'Box','off', ...
        'FontName','Arial','FontSize',9.0,'Units','normalized');
    leg.Position = [.15 .88 .80 .065];
    leg.ItemTokenSize = [19 10];
    drawnow;
    stem = fullfile(figDir,sprintf('runtime_alpha%d_vector',round(100*B.alphaList(ia))));
    set(fig,'UserData',struct('alphaRaw',B.alphaList(ia),'repetitions',100, ...
        'errorBars','25th--75th percentiles; linear interpolation; not confidence intervals', ...
        'source','Recorded MATLAB measurements, 2026-12-17; m=k-126'));
    print(fig,[stem '.pdf'],'-dpdf','-painters');
    print(fig,[stem '.png'],'-dpng','-r600');
    savefig(fig,[stem '.fig']);
    % A monochrome proof checks the redundant marker/line encoding.
    for h = reshape(seriesHandles,1,[])
        h.Color = [.18 .18 .18];
    end
    print(fig,[stem '_grayscale.png'],'-dpng','-r180');
    close(fig);
end
assert(checkedPoints == 336 && is == 33600);
check = struct('sourceRepetitions',100,'plottedMedianPoints',checkedPoints, ...
    'plottedSeries',24,'rawTimingValuesExported',is,'medianMatchesSavedMat',true, ...
    'totalMatchesMaskPlusOnline',true,'runtimeRecomputed',true, ...
    'figureWidthInches',7.03,'figureHeightInches',3.12,'sharedYLimitsMicroseconds',limits, ...
    'axesLineWidthPoints',.75,'seriesLineWidthPoints',.9, ...
    'minimumFontSizePoints',9.0,'markerDiameterPoints',markerSize, ...
    'axesBox','off','frameSides','all','tickSides','left,bottom', ...
    'topRightFrame','plain line without ticks', ...
    'tickDirection','in','majorTickLengthNormalized',.03, ...
    'xMajorTicks',majorX,'xMinorTicks',minorX,'verticalGuide',1250158, ...
    'yMajorTicks',yticksCommon,'gridLines',false);
fid = fopen(fullfile(dataDir,'publication_figure_checks.json'),'w');
fprintf(fid,'%s\n',jsonencode(check));
fclose(fid);
fprintf('Publication figures complete: %d medians, %d raw timing values.\n',checkedPoints,is);
end
