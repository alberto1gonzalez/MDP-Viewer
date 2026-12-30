function visor_MDP_espectral_v23
% Visor integrado de MDP Tekscan. Modulos 1-6. MATLAB R2025b.
% Version 17: corrige la orientacion de vectores en el calculo del COP.
[f,p]=uigetfile('*.csv','Seleccionar CSV Tekscan');if isequal(f,0),return;end
[P,t,dx,dy,area,ids]=readTekscan17(fullfile(p,f));
[nr,nc,nf]=size(P);x=(0:nc-1)*dx;y=(0:nr-1)*dy;
[FX,FY]=meshgrid((-floor(nc/2):ceil(nc/2)-1)/(nc*dx),(-floor(nr/2):ceil(nr/2)-1)/(nr*dy));
R=hypot(FX,FY);fcmax=min(1/(2*dx),1/(2*dy));edges=linspace(0,fcmax,61);centers=(edges(1:end-1)+edges(2:end))/2;
fig=figure('Name','Visor MDP espectral V23','NumberTitle','off','Color','w','Units','normalized','Position',[.035 .055 .93 .88]);
a1=axes(fig,'Position',[.045 .615 .265 .245]);a2=axes(fig,'Position',[.365 .615 .26 .245]);a3=axes(fig,'Position',[.665 .615 .255 .245]);
a4=axes(fig,'Position',[.075 .225 .34 .205]);a5=axes(fig,'Position',[.555 .225 .34 .205]);
h1=imagesc(a1,x,y,zeros(nr,nc));h2=imagesc(a2,FX(1,:),FY(:,1),zeros(nr,nc));
h4=imagesc(a4,x,y,zeros(nr,nc));h5=imagesc(a5,x,y,zeros(nr,nc));
for a=[a1 a4 a5],axis(a,'image');set(a,'YDir','reverse');xlabel(a,'X (cm)');ylabel(a,'Y (cm)');colorbar(a);end
axis(a2,'image');set(a2,'YDir','normal');colorbar(a2);xlabel(a2,'fx (ciclos/cm)');ylabel(a2,'fy (ciclos/cm)');hold(a2,'on');
ring=plot(a2,nan,nan,'w--','LineWidth',1.5);linkaxes([a1 a4 a5],'xy');
yyaxis(a3,'left');curve=plot(a3,centers,zeros(size(centers)),'b-');ylabel(a3,'Potencia media');hold(a3,'on');
yyaxis(a3,'right');cum=plot(a3,centers,zeros(size(centers)),'m-');ylim(a3,[0 100]);ylabel(a3,'Energia acumulada (%)');
yyaxis(a3,'left');cutline=xline(a3,.2,'r--');xlim(a3,[0 fcmax]);xlabel(a3,'Frecuencia radial (ciclos/cm)');grid(a3,'on');
energy=uicontrol(fig,'Style','text','Units','normalized','Position',[.68 .515 .265 .038],'BackgroundColor','w','ForegroundColor',[.24 .1 .43],'FontWeight','bold','FontSize',11);
textUI(fig,'Frame',[.04 .92 .07 .03]);eFrame=editUI(fig,num2str(min(209,nf)),[.11 .915 .06 .045],@refresh);
textUI(fig,'Corte (ciclos/cm)',[.19 .92 .14 .03]);eCut=editUI(fig,'0.20',[.33 .915 .07 .045],@refresh);
sCut=uicontrol(fig,'Style','slider','Units','normalized','Position',[.42 .92 .17 .03],'Min',0,'Max',fcmax,'Value',min(.2,fcmax),'Callback',@slideCut);
pop=uicontrol(fig,'Style','popupmenu','Units','normalized','Position',[.62 .915 .32 .045], ...
 'String',{'Pasa-bajo ideal','Pasa-bajo gaussiano','Pasa-alto ideal','Pasa-alto gaussiano'},'Callback',@refresh);
check=uicontrol(fig,'Style','checkbox','Units','normalized','Position',[.045 .52 .20 .04],'String','Zoom automatico','BackgroundColor','w','Value',1,'Callback',@refresh);
buttonUI(fig,'Vista completa',[.26 .52 .13 .04],@fullView);
metrics=uicontrol(fig,'Style','text','Units','normalized','Position',[.06 .012 .43 .07],'BackgroundColor','w','HorizontalAlignment','left','FontSize',11);
buttonUI(fig,'Informe de resultados',[.765 .018 .18 .05],@report);
buttonUI(fig,'Concentraciones (modulo 3)',[.765 .082 .18 .045],@concentrations);
buttonUI(fig,'Comparar gradientes (modulo 4)',[.54 .025 .19 .052],@module4);
buttonUI(fig,'Analisis temporal (modulo 5)',[.54 .082 .19 .045],@module5);
buttonUI(fig,'Trayectorias y COP (modulo 6)',[.305 .082 .19 .045],@module6);
buttonUI(fig,'Volver a preanalisis',[.305 .018 .19 .048],@backToPre);
buttonUI(fig,'Marcar analizada y volver',[.045 .135 .20 .042],@completeSelected);
latest=struct();refresh();set(fig,'Visible','off');
pre=figure('Name','Preanalisis MDP | V23','NumberTitle','off','Color','w', ...
 'Units','normalized','Position',[.08 .09 .84 .80],'CloseRequestFcn',@closePre);
selected=0;selectedEpisode=0;status={};candidates=[];episodeRows=[];visibleCandidates=[];
textUI(pre,'PREANALISIS | Inventario automatico de contactos y pisadas candidatas',[.04 .93 .9 .05]);
summary=uicontrol(pre,'Style','text','Units','normalized','Position',[.04 .82 .92 .095], ...
 'BackgroundColor','w','HorizontalAlignment','left','FontSize',11);
textUI(pre,'Umbral relativo (% max):',[.04 .765 .20 .035]);
preThr=editUI(pre,'10',[.245 .76 .075 .045],@(~,~)runPre());
buttonUI(pre,'Recalcular preanalisis',[.35 .76 .20 .05],@(~,~)runPre());
buttonUI(pre,'Abrir pisada seleccionada',[.58 .76 .26 .05],@openSelected);
textUI(pre,'EPISODIOS DE CONTACTO (seleccione un episodio)',[.04 .705 .9 .035]);
epTable=uitable(pre,'Units','normalized','Position',[.04 .42 .92 .28], ...
 'ColumnName',{'Episodio','Inicio','Fin','Frames activos','Pares consecutivos','Duracion s','Con candidatas','N candidatas'}, ...
 'ColumnEditable',false(1,8),'CellSelectionCallback',@selectEpisode);
textUI(pre,'PISADAS CANDIDATAS DEL EPISODIO SELECCIONADO',[.04 .365 .9 .035]);
preTable=uitable(pre,'Units','normalized','Position',[.04 .07 .92 .29], ...
 'ColumnName',{'Pisada','Episodio','Inicio','Fin','Duracion s','Frames','Pares','Frame max fuerza','Fuerza max N','Estado'}, ...
 'ColumnEditable',false(1,10),'CellSelectionCallback',@selectRow);
buttonUI(pre,'Vista general del rastro',[.85 .76 .12 .05],@showRastro22);
runPre();
 function completeSelected(varargin)
  if selected>=1 && selected<=numel(status)
   status{selected}='Analizada';updatePreTable();
  end
  backToPre();
 end
 function closePre(varargin)
  if isgraphics(fig),delete(fig);end
  delete(pre);
 end
 function backToPre(varargin)
  if isgraphics(pre),set(pre,'Visible','on');figure(pre);end
  if isgraphics(fig),set(fig,'Visible','off');end
 end
 function selectEpisode(~,ev)
  if isempty(ev.Indices),return;end
  ee=ev.Indices(1);
  if ee<1 || ee>size(episodeRows,1),return;end
  selectedEpisode=ee;selected=0;updatePreTable();
 end
 function selectRow(~,ev)
  if isempty(ev.Indices),return;end
  ix=ev.Indices(1);
  if ix<1 || ix>numel(visibleCandidates),return;end
  selected=visibleCandidates(ix);
  if selected>=1 && selected<=numel(status)
   openSelected();
  end
 end
 function openSelected(varargin)
  if isempty(candidates) || selectedEpisode<1,return;end
  if selected<1 || selected>numel(candidates)
   if isempty(visibleCandidates),return;end
   selected=visibleCandidates(1);
  end
  row=candidates(selected);
  status{selected}='En analisis';updatePreTable();
  set(eFrame,'String',num2str(row.representative));refresh();
  set(fig,'Visible','on');figure(fig);
  set(pre,'Visible','off');
 end
 function runPre(varargin)
  thr=str2double(get(preThr,'String'));
  if ~isfinite(thr),thr=10;end
  thr=max(.01,min(100,thr));set(preThr,'String',num2str(thr));
  active=false(nf,1);sensels=zeros(nf,1);forces=zeros(nf,1);peaks=zeros(nf,1);
  components=cell(nf,1);
  for kk=1:nf
   A=double(P(:,:,kk));pos=A>0;
   sensels(kk)=nnz(pos);active(kk)=sensels(kk)>0;
   forces(kk)=sum(A(pos))*area*.1;peaks(kk)=max(A(:));
   if ~active(kk),continue;end
   mask=pos & A>=peaks(kk)*thr/100;
   cc=bwconncomp(mask,8);items=struct('idx',{},'cx',{},'cy',{},'n',{},'force',{});
   for jj=1:cc.NumObjects
    ix=cc.PixelIdxList{jj};[rr,cl]=ind2sub([nr nc],ix);
    items(jj).idx=ix;items(jj).cx=mean(x(cl));items(jj).cy=mean(y(rr));
    items(jj).n=numel(ix);items(jj).force=sum(A(ix))*area*.1;
   end
   components{kk}=items;
  end
  starts=find(active & ~[false;active(1:end-1)]);
  ends=find(active & ~[active(2:end);false]);
  episodeRows=zeros(numel(starts),6);
  candidates=struct('episode',{},'first',{},'last',{},'frames',{},'pairs',{},'representative',{},'force',{});
  for ee=1:numel(starts)
   lo=starts(ee);hi=ends(ee);
   episodeRows(ee,:)=[ee ids(lo) ids(hi) hi-lo+1 hi-lo t(hi)-t(lo)];
   tracks=struct('lastIdx',{},'cx',{},'cy',{},'lastK',{},'frames',{},'forces',{});
   for kk=lo:hi
    items=components{kk};used=false(1,numel(items));
    for tr=1:numel(tracks)
     if tracks(tr).lastK~=kk-1,continue;end
     best=0;bestScore=-inf;
     for jj=1:numel(items)
      if used(jj),continue;end
      dist=hypot(items(jj).cx-tracks(tr).cx,items(jj).cy-tracks(tr).cy);
      if dist>5,continue;end
      ov=numel(intersect(tracks(tr).lastIdx,items(jj).idx));
      score=ov/max(1,numel(tracks(tr).lastIdx)+items(jj).n-ov);
      if ov==0,score=-1-dist/5;end
      if score>bestScore,bestScore=score;best=jj;end
     end
     if best>0
      used(best)=true;tracks(tr).lastIdx=items(best).idx;
      tracks(tr).cx=items(best).cx;tracks(tr).cy=items(best).cy;
      tracks(tr).lastK=kk;tracks(tr).frames(end+1)=kk;
      tracks(tr).forces(end+1)=items(best).force;
     end
    end
    for jj=find(~used)
     tr=struct('lastIdx',items(jj).idx,'cx',items(jj).cx,'cy',items(jj).cy, ...
      'lastK',kk,'frames',kk,'forces',items(jj).force);
     tracks(end+1)=tr;
    end
   end
   for tr=1:numel(tracks)
    fs=tracks(tr).frames;[fm,jj]=max(tracks(tr).forces);
    candidates(end+1)=struct('episode',ee,'first',fs(1),'last',fs(end), ...
     'frames',numel(fs),'pairs',sum(diff(fs)==1), ...
     'representative',fs(jj),'force',fm);
   end
  end
  status=repmat({'Pendiente'},1,numel(candidates));selected=0;selectedEpisode=0;
  counts=zeros(size(episodeRows,1),1);
  for ii=1:numel(candidates)
   counts(candidates(ii).episode)=counts(candidates(ii).episode)+1;
  end
  episodeData=cell(size(episodeRows,1),8);
  for ee=1:size(episodeRows,1)
   episodeData(ee,1:6)=num2cell(episodeRows(ee,:));
   if counts(ee)>0,episodeData{ee,7}='Si';else,episodeData{ee,7}='No';end
   episodeData{ee,8}=counts(ee);
  end
  set(epTable,'Data',episodeData);
  set(summary,'String',sprintf(['CSV: %s | Total %d frames | Activos %d | Vacios %d | Episodios %d | Pisadas candidatas %d\n', ...
   'Sensores activos: max %d | Area maxima %.2f cm2 | Pmax global %.2f kPa | Fuerza maxima %.2f N\n', ...
   'Pares consecutivos activos %d. Pisadas candidatas: umbral %.2f%% y asociacion espacial (8 vecinos, <=5 cm).'], ...
   f,nf,nnz(active),nf-nnz(active),numel(starts),numel(candidates), ...
   max(sensels),max(sensels)*area,max(peaks),max(forces),sum(active(1:end-1)&active(2:end)),thr));
  updatePreTable();
 end
 function updatePreTable()
  if selectedEpisode<1 || selectedEpisode>size(episodeRows,1)
   visibleCandidates=[];
  else
   visibleCandidates=find([candidates.episode]==selectedEpisode);
  end
  data=cell(numel(visibleCandidates),10);
  for row=1:numel(visibleCandidates)
   ii=visibleCandidates(row);c=candidates(ii);
   data(row,:)={ii,c.episode,ids(c.first),ids(c.last),t(c.last)-t(c.first), ...
    c.frames,c.pairs,ids(c.representative),c.force,status{ii}};
  end
  set(preTable,'Data',data);
 end
 function showRastro22(varargin)
  w=figure('Name','Vista general del rastro','NumberTitle','off', ...
   'Color','w','Units','normalized','Position',[.08 .08 .84 .84]);
  G=max(P,[],3);
  lim=max(1,double(max(G(:))));
  ax=axes(w,'Position',[.20 .57 .60 .34]);
  imagesc(ax,x,y,G);axis(ax,'image');
  set(ax,'YDir','reverse');caxis(ax,[0 lim]);colorbar(ax);
  xlabel(ax,'X (cm)');ylabel(ax,'Y (cm)');
  title(ax,'Rastro completo: maxima presion por sensor (kPa)');
  n=size(episodeRows,1);
  cols=min(3,max(1,n));rows=ceil(n/cols);
  for ee=1:n
   lo=find(ids==episodeRows(ee,2),1);
   hi=find(ids==episodeRows(ee,3),1);
   if isempty(lo)||isempty(hi),continue;end
   M=max(P(:,:,lo:hi),[],3);
   col=mod(ee-1,cols);row=floor((ee-1)/cols);
   a=axes(w,'Position',[.06+col*.90/cols, ...
    .10+(rows-1-row)*.36/rows,.82/cols,.28/rows]);
   imagesc(a,x,y,M);axis(a,'image');
   set(a,'YDir','reverse');caxis(a,[0 lim]);
   title(a,sprintf('Episodio %d | %d-%d',ee,ids(lo),ids(hi)));
  end
 end
 function slideCut(varargin),set(eCut,'String',sprintf('%.4f',get(sCut,'Value')));refresh();end
 function fullView(varargin),set(check,'Value',0);refresh();end
 function [k,fc,z,F,H,zf]=current()
  k=str2double(get(eFrame,'String'));if ~isfinite(k),k=1;end;k=max(1,min(nf,round(k)));set(eFrame,'String',num2str(k));
  fc=str2double(get(eCut,'String'));if ~isfinite(fc),fc=.2;end;fc=max(0,min(fcmax,fc));
  set(eCut,'String',sprintf('%.4f',fc));set(sCut,'Value',fc);
  z=double(P(:,:,k));F=fftshift(fft2(z));H=filterMask(fc,get(pop,'Value'));
  zf=real(ifft2(ifftshift(F.*H)));
 end
 function H=filterMask(fc,mode)
  if fc==0,low=double(R==0);elseif mode==1||mode==3,low=double(R<=fc);
  else,low=exp(-log(2)*(R/fc).^2);end
  if mode>=3,H=1-low;else,H=low;end
 end
 function refresh(varargin)
  [k,fc,z,F,H,zf]=current();power=abs(F).^2;res=z-zf;
  set(h1,'CData',z);set(h2,'CData',log10(1+abs(F)));set(h4,'CData',zf);set(h5,'CData',res);
  rm=max(abs(res(:)));if rm==0,rm=1;end;caxis(a5,[-rm rm]);
  title(a1,sprintf('Original: frame %d, t=%.2f s',ids(k),t(k)));title(a2,'log10(1+|FFT|)');title(a3,'Espectro radial');
  title(a4,sprintf('Filtrado | max %.2f kPa',max(zf(:))));title(a5,sprintf('Residuo | max abs %.2f kPa',max(abs(res(:)))));
  th=linspace(0,2*pi,250);set(ring,'XData',fc*cos(th),'YData',fc*sin(th));set(cutline,'Value',fc);
  rad=nan(size(centers));cumul=zeros(size(centers));valid=R<=fcmax;dc=sum(power(valid));
  for j=1:numel(centers)
   mask=R>=edges(j)&R<edges(j+1);if any(mask(:)),rad(j)=mean(power(mask))/(nr*nc)^2;end
   if dc>0,cumul(j)=100*sum(power(R<=centers(j)))/dc;end
  end
  set(curve,'YData',rad);set(cum,'YData',cumul);yyaxis(a3,'left');good=rad(isfinite(rad));
  if ~isempty(good),ylim(a3,[0 max(max(good)*1.1,eps)]);end
  if get(check,'Value')&&any(z(:)>0)
   [r,c]=find(z>0);pad=3;
   xlim(a1,[max(0,min(c)-1-pad)*dx min(nc-1,max(c)-1+pad)*dx]);
   ylim(a1,[max(0,min(r)-1-pad)*dy min(nr-1,max(r)-1+pad)*dy]);
  else,xlim(a1,[0 (nc-1)*dx]);ylim(a1,[0 (nr-1)*dy]);end
  den=sum(power(:));if den>0,kept=100*sum(power(:).*H(:).^2)/den;else,kept=0;end
  m0=max(z(:));m1=max(zf(:));if m0>0,delta=100*(m1-m0)/m0;else,delta=0;end
  force0=sum(z(:))*area*.1;force1=sum(zf(:))*area*.1;neg=nnz(zf< -1e-9);
  set(energy,'String',sprintf('Energia conservada por filtro: %.2f %%',kept));
  set(metrics,'String',sprintf('Variacion del maximo: %+.2f %%\nPixeles negativos: %d de %d',delta,neg,nr*nc));
  names=get(pop,'String');latest=struct('filename',fullfile(p,f),'frame',ids(k),'time',t(k), ...
   'filter',names{get(pop,'Value')},'cutoff',fc,'energy',kept,'maxOriginal',m0, ...
   'maxFiltered',m1,'deltaMax',delta,'forceOriginal',force0,'forceFiltered',force1, ...
   'negative',neg,'total',nr*nc,'residualMax',max(abs(res(:))));drawnow limitrate;
 end
 function concentrations(varargin)
  [k,~,z,~,~,zf]=current();M=false(nr,nc);
  for rr=2:nr-1
   for cc=2:nc-1
    v=z(rr,cc);nb=z(rr-1:rr+1,cc-1:cc+1);nb(2,2)=-inf;M(rr,cc)=v>0&&v>max(nb(:));
   end
  end
  [r,c]=find(M);if ~isempty(r),ix=sub2ind([nr nc],r,c);[~,ord]=sort(z(ix),'descend');r=r(ord);c=c(ord);end
  [gy,gx]=gradient(z,dy,dx);grad=hypot(gx,gy);
  w=figure('Name',sprintf('Modulo 3 | Frame %d',ids(k)),'NumberTitle','off','Color','w','Units','normalized','Position',[.10 .13 .82 .72]);
  ax=axes(w,'Position',[.055 .42 .27 .48]);bx=axes(w,'Position',[.39 .42 .27 .48]);cx=axes(w,'Position',[.72 .42 .25 .48]);
  imagesc(ax,x,y,z);hold(ax,'on');if ~isempty(r),plot(ax,x(c),y(r),'r+','MarkerSize',9,'LineWidth',1.5);end
  title(ax,sprintf('Maximos locales originales (%d)',numel(r)));imagesc(bx,x,y,grad);title(bx,'Gradiente (kPa/cm)');
  imagesc(cx,x,y,zf);title(cx,'MDP filtrado (kPa)');linkaxes([ax bx cx],'xy');
  for aa=[ax bx cx],axis(aa,'image');set(aa,'YDir','reverse');xlabel(aa,'X (cm)');ylabel(aa,'Y (cm)');colorbar(aa);end
  if any(z(:)>0),[ra,ca]=find(z>0);pad=3;
   xl=[max(0,min(ca)-1-pad)*dx min(nc-1,max(ca)-1+pad)*dx];
   yl=[max(0,min(ra)-1-pad)*dy min(nr-1,max(ra)-1+pad)*dy];
  else,xl=[0 (nc-1)*dx];yl=[0 (nr-1)*dy];end
  setZoom17(ax,xl,yl);
  buttonUI(w,'Zoom a zona activa',[.06 .93 .17 .045],@(~,~)setZoom17(ax,xl,yl));
  buttonUI(w,'Vista completa',[.25 .93 .15 .045],@(~,~)setZoom17(ax,[0 (nc-1)*dx],[0 (nr-1)*dy]));
  n=min(30,numel(r));if n>0,ix=sub2ind([nr nc],r(1:n),c(1:n));tab=[r(1:n),c(1:n),x(c(1:n))',y(r(1:n))',z(ix),zf(ix)];else,tab=zeros(0,6);end
  uitable(w,'Units','normalized','Position',[.16 .07 .68 .28],'Data',tab, ...
   'ColumnName',{'Fila','Columna','X cm','Y cm','Original kPa','Filtrado kPa'});
  textUI(w,'Cruces rojas: maximos estrictos de 8 vecinos. Gradiente sobre original.',[.07 .355 .85 .045]);
 end
 function module4(varargin)
  [ka,fc,~,~,~,~]=current();kb=min(nf,ka+1);
  w=figure('Name','Modulo 4 | Comparacion de gradientes','NumberTitle','off','Color','w','Units','normalized','Position',[.08 .07 .84 .84]);
  aa=axes(w,'Position',[.06 .57 .35 .30]);ab=axes(w,'Position',[.57 .57 .35 .30]);ad=axes(w,'Position',[.06 .18 .35 .29]);av=axes(w,'Position',[.57 .18 .35 .29]);
  ha=imagesc(aa,x,y,zeros(nr,nc));hb=imagesc(ab,x,y,zeros(nr,nc));hd=imagesc(ad,x,y,zeros(nr,nc));hvimg=imagesc(av,x,y,zeros(nr,nc));
  for a=[aa ab ad av],axis(a,'image');set(a,'YDir','reverse');xlabel(a,'X (cm)');ylabel(a,'Y (cm)');colorbar(a);end
  linkaxes([aa ab ad av],'xy');hold(aa,'on');hold(ab,'on');hold(av,'on');
  ma=plot(aa,nan,nan,'y.','MarkerSize',9);mb=plot(ab,nan,nan,'y.','MarkerSize',9);q=quiver(av,nan,nan,nan,nan,'k','AutoScale','on');
  textUI(w,'Frame B:',[.07 .925 .08 .035]);eb=editUI(w,num2str(kb),[.16 .92 .08 .045],@redraw4);
  textUI(w,'Filtro local:',[.29 .925 .11 .035]);
  lf=uicontrol(w,'Style','popupmenu','Units','normalized','Position',[.40 .92 .23 .045], ...
   'String',{'Sin filtrar','Pasa-bajo ideal','Pasa-bajo gaussiano','Pasa-alto ideal','Pasa-alto gaussiano'}, ...
   'Value',get(pop,'Value')+1,'Callback',@redraw4);
  textUI(w,'Umbral (% max):',[.425 .785 .13 .035]);et=editUI(w,'30',[.46 .735 .08 .045],@redraw4);
  textUI(w,'Corte (ciclos/cm):',[.425 .665 .13 .035]);ec=editUI(w,sprintf('%.4f',fc),[.46 .615 .08 .045],@redraw4);
  textUI(w,'Amarillo: alto gradiente',[.425 .565 .13 .035]);
  buttonUI(w,'Zoom contacto',[.64 .92 .15 .045],@zoom4);
  buttonUI(w,'Vista completa',[.81 .92 .15 .045],@(~,~)setZoom17(aa,[0 (nc-1)*dx],[0 (nr-1)*dy]));
  stats=uicontrol(w,'Style','text','Units','normalized','Position',[.07 .035 .87 .085],'BackgroundColor','w','HorizontalAlignment','left','FontSize',10);
  roi=[0 (nc-1)*dx 0 (nr-1)*dy];redraw4();
  function zf=filt4(k)
   z=double(P(:,:,k));mode=get(lf,'Value');if mode==1,zf=z;return;end
   ccut=str2double(get(ec,'String'));if ~isfinite(ccut),ccut=.2;end;ccut=max(0,min(fcmax,ccut));
   set(ec,'String',sprintf('%.4f',ccut));HH=filterMask(ccut,mode-1);
   zf=real(ifft2(ifftshift(fftshift(fft2(z)).*HH)));
  end
  function redraw4(varargin)
   kb=str2double(get(eb,'String'));if ~isfinite(kb),kb=min(nf,ka+1);end;kb=max(1,min(nf,round(kb)));set(eb,'String',num2str(kb));
   za=filt4(ka);zb=filt4(kb);[ay,ax]=gradient(za,dy,dx);[by,bx]=gradient(zb,dy,dx);
   ga=hypot(ax,ay);gb=hypot(bx,by);dg=gb-ga;
   set(ha,'CData',ga);set(hb,'CData',gb);set(hd,'CData',dg);set(hvimg,'CData',ga);
   lim=max(abs(dg(:)));if lim==0,lim=1;end;caxis(ad,[-lim lim]);
   title(aa,sprintf('Gradiente A: frame %d (kPa/cm)',ids(ka)));title(ab,sprintf('Gradiente B: frame %d (kPa/cm)',ids(kb)));
   title(ad,'Cambio de magnitud B - A (kPa/cm)');title(av,'Vectores de gradiente A (submuestreados)');
   rr=2:3:nr-1;cc=2:3:nc-1;[XX,YY]=meshgrid(x(cc),y(rr));
   set(q,'XData',XX,'YData',YY,'UData',ax(rr,cc),'VData',ay(rr,cc));
   pct=str2double(get(et,'String'));if ~isfinite(pct),pct=30;end;pct=max(0,min(100,pct));set(et,'String',num2str(pct));
   maskA=ga>=max(ga(:))*pct/100 & ga>0;maskB=gb>=max(gb(:))*pct/100 & gb>0;
   [ra,ca]=find(maskA);[rb,cb]=find(maskB);set(ma,'XData',x(ca),'YData',y(ra));set(mb,'XData',x(cb),'YData',y(rb));
   nearA=nnz(ga<=max(ga(:))*.05 & P(:,:,ka)>0);nearB=nnz(gb<=max(ga(:))*.05 & P(:,:,kb)>0);
   set(stats,'String',sprintf(['Gradiente maximo A %.2f | B %.2f kPa/cm | Cambio maximo absoluto %.2f kPa/cm\n', ...
    'Celdas con gradiente alto (>= %.1f %% maximo propio): A %d, B %d | Gradiente bajo: A %d, B %d'], ...
    max(ga(:)),max(gb(:)),max(abs(dg(:))),pct,nnz(maskA),nnz(maskB),nearA,nearB));
   contact=(P(:,:,ka)>0)|(P(:,:,kb)>0);if any(contact(:))
    [r,c]=find(contact);pad=3;roi=[max(0,min(c)-1-pad)*dx min(nc-1,max(c)-1+pad)*dx max(0,min(r)-1-pad)*dy min(nr-1,max(r)-1+pad)*dy];
   end
   zoom4();
  end
  function zoom4(varargin),setZoom17(aa,roi(1:2),roi(3:4));end
 end
 function module5(varargin)
  [k,~,~,~,~,~]=current();module56(P,t,dx,dy,ids,k,5);
 end
 function module6(varargin)
  [k,~,~,~,~,~]=current();module56(P,t,dx,dy,ids,k,6);
 end
 function report(varargin)
  v=latest;txt=sprintf(['INFORME DE FILTRADO ESPECTRAL MDP\nCSV: %s\nFrame: %d | Tiempo: %.3f s\nFiltro: %s\n', ...
   'Frecuencia de corte: %.4f ciclos/cm\nEnergia conservada: %.2f %%\nPresion maxima original: %.3f kPa\n', ...
   'Presion maxima filtrada: %.3f kPa\nVariacion: %+.2f %%\nFuerza algebraica original: %.3f N\n', ...
   'Fuerza algebraica filtrada: %.3f N\nPixeles negativos: %d de %d\nResidual maximo: %.3f kPa\n', ...
   'Fuerza filtrada: comprobacion matematica de la componente DC, no nueva medicion.\n'], ...
   v.filename,v.frame,v.time,v.filter,v.cutoff,v.energy,v.maxOriginal,v.maxFiltered,v.deltaMax, ...
   v.forceOriginal,v.forceFiltered,v.negative,v.total,v.residualMax);
  w=figure('Name','Informe de resultados','NumberTitle','off','Color','w','Units','normalized','Position',[.23 .2 .56 .58]);
  uicontrol(w,'Style','edit','Units','normalized','Position',[.04 .13 .92 .82],'Max',2,'Min',0,'Enable','inactive', ...
   'HorizontalAlignment','left','FontName','Consolas','String',regexp(txt,'\n','split'));
  buttonUI(w,'Guardar TXT',[.70 .025 .25 .07],@saveText);
  function saveText(varargin)
   [fn,folder]=uiputfile('*.txt','Guardar informe',sprintf('Informe_MDP_frame_%04d.txt',v.frame));if isequal(fn,0),return;end
   fid=fopen(fullfile(folder,fn),'wt');if fid<0,errordlg('No se pudo crear TXT');return;end
   cleaner=onCleanup(@()fclose(fid));fprintf(fid,'%s',txt);
  end
 end
end
function textUI(w,s,pos)
 uicontrol(w,'Style','text','Units','normalized','Position',pos,'String',s,'BackgroundColor','w');
end
function h=editUI(w,s,pos,cb)
 h=uicontrol(w,'Style','edit','Units','normalized','Position',pos,'String',s,'Callback',cb);
end
function buttonUI(w,s,pos,cb)
 uicontrol(w,'Style','pushbutton','Units','normalized','Position',pos,'String',s,'Callback',cb);
end
function setZoom17(a,xl,yl),xlim(a,xl);ylim(a,yl);end
function module56(P,t,dx,dy,ids,initialFrame,mode)
% Shared tracking engine for modules 5 and 6; pressure data are unchanged.
[nr,nc,nf]=size(P);x=(0:nc-1)*dx;y=(0:nr-1)*dy;
if mode==5,name='Modulo 5 | Seguimiento espacial';else,name='Modulo 6 | Trayectorias y COP';end
w=figure('Name',name,'NumberTitle','off','Color','w','Units','normalized','Position',[.06 .05 .88 .88]);
textUI(w,'Frame',[.035 .94 .065 .03]);ef=editUI(w,num2str(initialFrame),[.10 .935 .075 .045],@redraw);
textUI(w,'Umbral (% max)',[.19 .94 .13 .03]);et=editUI(w,'10',[.32 .935 .07 .045],@retrack);
buttonUI(w,'Seguir desde frame actual',[.41 .935 .21 .048],@newSeed);
buttonUI(w,'Anterior',[.65 .935 .13 .048],@(~,~)move(-1));
buttonUI(w,'Siguiente',[.80 .935 .13 .048],@(~,~)move(1));
if mode==6
 zoomGeneral=false;
 zoomButton=uicontrol(w,'Style','pushbutton','Units','normalized', ...
  'Position',[.79 .878 .16 .042],'String','Vista general', ...
  'Callback',@toggleZoom);
end
a1=axes(w,'Position',[.07 .55 .36 .30]);a2=axes(w,'Position',[.57 .55 .36 .30]);
a3=axes(w,'Position',[.07 .16 .36 .28]);a4=axes(w,'Position',[.57 .16 .36 .28]);
info=uicontrol(w,'Style','text','Units','normalized','Position',[.05 .035 .9 .075], ...
 'BackgroundColor','w','HorizontalAlignment','left','FontSize',10);
seed=max(1,min(nf,round(initialFrame)));track=cell(nf,1);data=nan(nf,8);
% Columns: Xmax Ymax Xgeo Ygeo Xcop Ycop Pmax Area
retrack();
 function k=frameValue()
  k=str2double(get(ef,'String'));if ~isfinite(k),k=seed;end
  k=max(1,min(nf,round(k)));set(ef,'String',num2str(k));
 end
 function threshold=thresholdValue()
  threshold=str2double(get(et,'String'));if ~isfinite(threshold),threshold=10;end
  threshold=max(.01,min(100,threshold));set(et,'String',num2str(threshold));
 end
 function cs=components(k,threshold)
  A=double(P(:,:,k));mask=A>0 & A>=max(A(:))*threshold/100;
  CC=bwconncomp(mask,8);cs=struct('idx',{},'cx',{},'cy',{},'n',{});
  for j=1:CC.NumObjects
   idx=CC.PixelIdxList{j};[r,c]=ind2sub([nr nc],idx);
   cs(j).idx=idx;cs(j).cx=mean(x(c));cs(j).cy=mean(y(r));cs(j).n=numel(idx);
  end
 end
 function newSeed(varargin),seed=frameValue();retrack();end
 function toggleZoom(varargin)
  zoomGeneral=~zoomGeneral;
  if zoomGeneral,set(zoomButton,'String','Vista local');
  else,set(zoomButton,'String','Vista general');end
  redraw();
 end
 function retrack(varargin)
  threshold=thresholdValue();track=cell(nf,1);data=nan(nf,8);
  cs=components(seed,threshold);if isempty(cs),redraw();return;end
  [~,j]=max([cs.n]);track{seed}=cs(j);
  for direction=[1 -1]
   previous=cs(j);
   if direction==1,frames=seed+1:nf;else,frames=seed-1:-1:1;end
   for k=frames
    cand=components(k,threshold);if isempty(cand),break;end
    dist=hypot([cand.cx]-previous.cx,[cand.cy]-previous.cy);
    overlap=zeros(1,numel(cand));
    for q=1:numel(cand),overlap(q)=numel(intersect(previous.idx,cand(q).idx));end
    if any(overlap>0)
     score=overlap./max(1,[cand.n]+previous.n-overlap);
     score(dist>5)=-inf;[best,jj]=max(score);if ~isfinite(best),break;end
    else
     [dmin,jj]=min(dist);if dmin>5,break;end
    end
    track{k}=cand(jj);previous=cand(jj);
   end
  end
  for k=1:nf
   if isempty(track{k}),continue;end
   idx=track{k}.idx;A=double(P(:,:,k));[r,c]=ind2sub([nr nc],idx);
   v=A(idx);[peak,j]=max(v);total=sum(v);if total<=0,continue;end
   % IMPORTANT: force identical column orientation to avoid implicit expansion.
   xc=x(c(:));yc=y(r(:));v=v(:);
   data(k,:)=[x(c(j)),y(r(j)),mean(xc),mean(yc), ...
    sum(xc(:).*v(:))/total,sum(yc(:).*v(:))/total,peak,numel(idx)*dx*dy];
  end
  redraw();
 end
 function move(d)
  set(ef,'String',num2str(max(1,min(nf,frameValue()+d))));redraw();
 end
 function redraw(varargin)
  k=frameValue();for ax=[a1 a2 a3 a4],cla(ax);end
  A=double(P(:,:,k));imagesc(a1,x,y,A);axis(a1,'image');set(a1,'YDir','reverse');colorbar(a1);
  xlabel(a1,'X (cm)');ylabel(a1,'Y (cm)');title(a1,sprintf('Frame %d | %.2f s',ids(k),t(k)));
  if ~isempty(track{k}) && ~(mode==6 && zoomGeneral)
   [r,c]=ind2sub([nr nc],track{k}.idx);
   xlim(a1,[max(0,min(x(c))-5) min(x(end),max(x(c))+5)]);
   ylim(a1,[max(0,min(y(r))-5) min(y(end),max(y(r))+5)]);
  else
   xlim(a1,[x(1) x(end)]);ylim(a1,[y(1) y(end)]);
  end
  if mode==5
   imagesc(a2,x,y,A);axis(a2,'image');set(a2,'YDir','reverse');colorbar(a2);hold(a2,'on');
   mask=A>0 & A>=max(A(:))*thresholdValue()/100;
   if any(mask(:)) && ~all(mask(:)),contour(a2,x,y,double(mask),[.5 .5],'y','LineWidth',1.5);end
   if ~isempty(track{k})
    main=false(nr,nc);main(track{k}.idx)=true;
    contour(a2,x,y,double(main),[.5 .5],'r','LineWidth',2);
   end
   hold(a2,'off');title(a2,'Amarillo: regiones | rojo: pisada seguida');
   plot(a3,t,data(:,8),'b-');xlabel(a3,'Tiempo (s)');ylabel(a3,'Area (cm^2)');title(a3,'Area de la pisada seguida');grid(a3,'on');
   yyaxis(a4,'left');plot(a4,t,data(:,7),'b-');ylabel(a4,'Pmax (kPa)');
   yyaxis(a4,'right');plot(a4,t,data(:,3),'r-',t,data(:,4),'m-');ylabel(a4,'Centro (cm)');
   xlabel(a4,'Tiempo (s)');title(a4,'Azul: Pmax | rojo: X | magenta: Y');grid(a4,'on');
   % Indicadores del fotograma actual en las curvas del modulo 5.
   xline(a3,t(k),'k--','LineWidth',1.1);
   if isfinite(data(k,8))
    hold(a3,'on');plot(a3,t(k),data(k,8),'ko','MarkerFaceColor','k','MarkerSize',7);hold(a3,'off');
   end
   yyaxis(a4,'left');xline(a4,t(k),'k--','LineWidth',1.1);
   if isfinite(data(k,7))
    hold(a4,'on');plot(a4,t(k),data(k,7),'bo','MarkerFaceColor','b','MarkerSize',7);hold(a4,'off');
   end
   yyaxis(a4,'right');hold(a4,'on');
   if isfinite(data(k,3)),plot(a4,t(k),data(k,3),'ro','MarkerFaceColor','r','MarkerSize',7);end
   if isfinite(data(k,4)),plot(a4,t(k),data(k,4),'mo','MarkerFaceColor','m','MarkerSize',7);end
   hold(a4,'off');
  else
   if ~isempty(track{k})
    hold(a1,'on');
    pmax=plot(a1,data(k,1),data(k,2),'r+','MarkerSize',11,'LineWidth',2);
    pgeo=plot(a1,data(k,3),data(k,4),'go','MarkerFaceColor','g');
    pcop=plot(a1,data(k,5),data(k,6),'o','Color',[1 .5 0], ...
     'MarkerFaceColor',[1 .5 0],'MarkerSize',7);
    hold(a1,'off');
    legend(a1,[pmax pgeo pcop],{'Maximo','Centro geometrico','COP'}, ...
     'Location','southwest','FontSize',8);
   end
   qmax=plot(a2,data(:,1),data(:,2),'r.-','LineWidth',1.2);hold(a2,'on');
   qgeo=plot(a2,data(:,3),data(:,4),'g.-','LineWidth',1.2);
   qcop=plot(a2,data(:,5),data(:,6),'.-','Color',[1 .5 0],'LineWidth',1.2);
   qframe=plot(a2,data(k,5),data(k,6),'ko','MarkerFaceColor','k');
   hold(a2,'off');set(a2,'YDir','reverse');axis(a2,'equal');grid(a2,'on');
   xlabel(a2,'X (cm)');ylabel(a2,'Y (cm)');title(a2,'Trayectorias espaciales');
   legend(a2,[qmax qgeo qcop qframe],{'Maximo','Centro geometrico','COP','Frame'},'Location','best');
   plot(a3,t,data(:,3),'r-',t,data(:,4),'m-',t,data(:,5),'b-',t,data(:,6),'c-');
   xlabel(a3,'Tiempo (s)');ylabel(a3,'Coordenada (cm)');title(a3,'Centros: X geo, Y geo, X COP, Y COP');
   legend(a3,{'X geo','Y geo','X COP','Y COP'},'Location','best');grid(a3,'on');
   speed=nan(nf,1);
   for j=2:nf
    if all(isfinite(data(j-1,5:6))) && all(isfinite(data(j,5:6))) && t(j)>t(j-1)
     speed(j)=hypot(data(j,5)-data(j-1,5),data(j,6)-data(j-1,6))/(t(j)-t(j-1));
    end
   end
   plot(a4,t,speed,'b-');xlabel(a4,'Tiempo (s)');ylabel(a4,'Velocidad COP (cm/s)');
   title(a4,'Velocidad del COP sin suavizar');grid(a4,'on');
  end
  if isempty(track{k})
   msg=sprintf('Frame %d: sin correspondencia con la pisada semilla %d.',ids(k),ids(seed));
  else
   msg=sprintf(['Semilla %d | Frame %d | Max (%.2f, %.2f) cm, %.2f kPa | ', ...
    'Centro (%.2f, %.2f) cm | COP (%.2f, %.2f) cm | Area %.2f cm2'], ...
    ids(seed),ids(k),data(k,1),data(k,2),data(k,7),data(k,3),data(k,4), ...
    data(k,5),data(k,6),data(k,8));
  end
  tracked=find(~cellfun(@isempty,track));
  if isempty(tracked),interval='Sin frames seguidos';
  else
   interval=sprintf('Intervalo seguido: %d a %d (%.2f a %.2f s), %d frames', ...
    ids(tracked(1)),ids(tracked(end)),t(tracked(1)),t(tracked(end)),numel(tracked));
  end
  set(info,'String',sprintf('%s\n%s',msg,interval));
 end
end
function [P,t,dx,dy,area,ids]=readTekscan17(file)
fid=fopen(file,'rt');if fid<0,error('No se puede abrir CSV');end
clean=onCleanup(@()fclose(fid));
nr=[];nc=[];dx=[];dy=[];area=[];P=[];t=[];ids=[];capacity=100;k=0;
while true
 s=fgetl(fid);if ~ischar(s),break;end
 keys={'ROWS','COLS','ROW_SPACING','COL_SPACING','SENSEL_AREA','END_FRAME'};
 for q=1:numel(keys)
  tok=regexp(s,['^' keys{q} '\s+([\d.]+)'],'tokens','once');
  if isempty(tok),continue;end
  v=str2double(tok{1});
  switch q
   case 1,nr=v;
   case 2,nc=v;
   case 3,dy=v;
   case 4,dx=v;
   case 5,area=v;
   case 6,capacity=v;
  end
 end
 tok=regexp(s,'^Frame\s+(\d+),\s*([\d.]+)','tokens','once');
 if isempty(tok),continue;end
 if isempty(nr)||isempty(nc),error('Faltan ROWS/COLS');end
 if isempty(P),P=zeros(nr,nc,max(100,capacity),'single');end
 k=k+1;if k>size(P,3),P(:,:,end+100)=single(0);end
 ids(k,1)=str2double(tok{1});t(k,1)=str2double(tok{2});
 for r=1:nr
  line=fgetl(fid);if ~ischar(line),error('Frame incompleto');end
  v=sscanf(strrep(line,',',' '),'%f').';
  if numel(v)~=nc,error('Frame %d fila %d incorrecta',ids(k),r);end
  P(r,:,k)=single(v);
 end
end
if k==0,error('No se encontraron frames');end
if isempty(dx)||isempty(dy),error('Falta separacion espacial');end
if isempty(area),area=dx*dy;end
P=P(:,:,1:k);fprintf('Leidos %d frames de %d x %d.\n',k,nr,nc);
end