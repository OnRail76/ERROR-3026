/* bot: juega ERROR 3026 leyendo la memoria. uso: bot juego.xex etiquetas.lbl cuadros semilla salida_dir [-pal] [cada_shot] [dificultad] */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include "libatari800.h"
static struct{char n[40];int a;}L[4000];static int nl;static UBYTE*M;
static int A(const char*n){for(int i=0;i<nl;i++)if(!strcmp(L[i].n,n))return L[i].a;fprintf(stderr,"falta %s\n",n);exit(1);}
static void shot(const char*d,const char*t,int f){char p[300];sprintf(p,"%s/%s%06d.raw",d,t,f);FILE*o=fopen(p,"wb");fwrite(libatari800_get_screen_ptr(),1,384*240,o);fclose(o);}
int main(int c,char**v){
  FILE*g=fopen(v[2],"r");char s[200];while(fgets(s,200,g)){unsigned a;char n[60];if(sscanf(s,"al %x .%39s",&a,n)==2){strcpy(L[nl].n,n);L[nl++].a=a;}}
  int N=atoi(v[3]);srand(atoi(v[4]));char*d=v[5];int pal=c>6&&!strcmp(v[6],"-pal");int cada=c>7?atoi(v[7]):0,dif=c>8?atoi(v[8]):1;
  char*args[]={"-xl",pal?"-pal":"-ntsc","-nobasic",v[1],NULL};
  if(!libatari800_init(4,args)){puts("init");return 1;}
  M=libatari800_get_main_memory_ptr();input_template_t in;
  int px=A("px"),py=A("py"),et=A("etype"),es=A("est"),ex=A("ex"),ey=A("ey"),ba=A("bact"),bx=A("bx"),by=A("by"),vm=A("vmode"),ar=A("arena"),wa=A("wave"),li=A("lives"),sc=A("score"),gs=A("gst"),sh=A("shon"),sr=A("shrec"),lag=A("lagc"),tk=A("tcks"),mp=A("MAP"),bs=A("boss"),bt=A("bst"),df=A("dif"),fr=A("frame"),pst=A("pst"),mi=A("mist"),mx=A("mix"),pi=A("pinv"),bvl=A("bvxl"),bvh=A("bvxh"),bvyl=A("bvyl"),bvyh=A("bvyh"),gA=A("gA");
  int la=-1,lw=-1,ll=-1,cur=0,maxe=0,hist[20]={0},lastfr=-1,stuck=0,over=0;long sumc=0;int lg0=0,tk0=0,shotleft=0,ob=0;
  static const int DX[9]={0,0,1,1,1,0,-1,-1,-1},DY[9]={0,-1,-1,0,1,1,1,0,-1},J[9]={0,1,9,8,10,2,6,4,5};
  for(int f=0;f<N;f++){
    libatari800_clear_input_array(&in);
    int play=M[vm]==2&&M[gs]<4;
    if(!play){ if(f>300&&(f%40)<3)in.trig0=1; if(M[vm]==1&&M[df]!=dif&&f>200&&f<400&&(f%10)<3){in.joy0=8;in.trig0=0;} }
    else{
      double best=-1e18;int bi=cur;int X=M[px]+5,Y=M[py]+8;int peligro=0;
      for(int m=0;m<9;m++){double q=0;
        for(int k=1;k<=4;k++){double t=k*7,x=X+DX[m]*t*(DX[m]&&DY[m]?.75:1.05),y=Y+DY[m]*t*(DX[m]&&DY[m]?1.15:1.6);
          int ch=0;for(int a=-3;a<=3;a+=5)for(int b=-4;b<=8;b+=6){int cx=((int)x+a)>>3,cy=((int)y+b)>>3;if(cx<0||cx>19||cy<0||cy>20||M[mp+cy*20+cx])ch=1;}if(ch){q-=600/k;break;}
          for(int i=0;i<16;i++)if(M[et+i]&&M[es+i]!=2){double ax=M[ex+i]+4-x,ay=(M[ey+i]+7-y)/1.6,r=sqrt(ax*ax+ay*ay);int big=M[et+i]==10;if(big)r-=8;if(M[es+i]==0)r+=6; if(r<34)q-=(34-r)*(34-r)*.5/k; if(r<9)q-=900/k; if(m==0&&k==1&&r<15&&M[es+i]==1)peligro=1;}
          for(int i=0;i<10;i++)if(M[ba+i]){double vx=((signed char)M[bvh+i]+M[bvl+i]/256.)/2,vy=((signed char)M[bvyh+i]+M[bvyl+i]/256.)/2;double ax=M[bx+i]+2+vx*t-x,ay=(M[by+i]+3+vy*t-y)/1.6,r=sqrt(ax*ax+ay*ay);if(r<9)q-=(9-r)*60/k;if(m==0&&k==1&&r<8)peligro=1;}
        }
        for(int tt=0;tt<=16;tt+=8)if(m){double X0=X+DX[m]*tt*.9,Y0=Y+DY[m]*tt*1.3;double bz=0;for(int i=0;i<16;i++)if(M[et+i]&&M[es+i]==1){double ax=M[ex+i]+4-X0,ay=(M[ey+i]+7-Y0)/1.6,r=sqrt(ax*ax+ay*ay);double u=DX[m],w=DY[m],nn=sqrt(u*u+w*w);double co=(ax*u+ay*w)/(r*nn+.1),pe=fabs(ax*w-ay*u)/nn;if(co>.8&&pe<6)bz=fmax(bz,200-r);}q+=bz;}
        if(M[bs]>=3&&M[bt]==1){double tx=80-X,ty=((M[bs]==4?34:100)-Y)/1.6;if(M[bs]==4){ if(m){ if(fabs(tx)>5) q+=(DX[m]*tx>0)*300; else if(DY[m]<0&&!DX[m]) q+=500;}} else {if(m){ if(fabs(ty)>6)q+=(DY[m]*ty>0)*300; else if(DX[m]*tx>0&&!DY[m])q+=500;}}}
        if(M[mi]){double r=fabs(M[mx]+4-X);q+=0;}
        {double mr=1e9,mx_=0,my_=0;for(int i=0;i<16;i++)if(M[et+i]&&M[es+i]==1){double ax=M[ex+i]+4-X,ay=(M[ey+i]+7-Y)/1.6,r=sqrt(ax*ax+ay*ay);if(r<mr)mr=r,mx_=ax,my_=ay;}if(mr<1e8&&mr>40&&m)q+=60*(DX[m]*mx_+DY[m]*my_)/mr;}
        q-=.02*((X-80)*(X-80)+(Y-84)*(Y-84)/2.5)*0.05; if(m==cur)q+=25; q+=rand()%20;
        if(q>best){best=q;bi=m;}
      }
      static int qx,qy,qt,rl;if(M[px]==qx&&M[py]==qy)qt++;else qt=0;qx=M[px];qy=M[py];if(qt>90){rl=25;cur=1+rand()%8;qt=0;} if(rl)rl--;else if(f%5==0)cur=bi; in.joy0=J[cur]; if(peligro&&!M[sh]&&!M[sr]&&!M[pi]&&(f&1))in.trig0=1;
    }
    libatari800_next_frame(&in);
    if(M[fr]==lastfr)stuck++;else stuck=0;lastfr=M[fr]; if(stuck>120){printf("COLGADO en %d\n",f);shot(d,"cuelgue",f);return 2;}
    if(play){int n=0;for(int i=0;i<16;i++)if(M[et+i])n++;hist[n]++;}
    if(play&&M[gs]==1){static int T;static short b_[2][420];if(!T)T=A("TILES");   /* decorado: roto solo si dura 40 cuadros */
      for(int c_=0;c_<420;c_++){int t=M[mp+c_],r=c_/20,k=c_%20;for(int b=0;b<2;b++){int m=0;if(t)for(int y=0;y<8;y++)for(int h=0;h<2;h++){int ad=0x8010+b*0x2000+(r*8+y)*40+k*2+h;if((M[ad]|M[T+t*16+y*2+h])!=M[ad])m=1;}
        if(!m)b_[b][c_]=0;else if(++b_[b][c_]==40)printf("DECORADO ROTO f%d bufer %d fila %d col %d baldosa %d gA%d michi %d,%d\n",f,b,r,k,t,M[gA],M[mi],M[mx]);}}}
    if(play&&(M[ar]!=la||M[wa]!=lw)){int lg=M[lag]|M[lag+1]<<8,t=M[tk]|M[tk+1]<<8;printf("cuadro %6d arena %d oleada %d vidas %d puntos %02X%02X%02X  lentos %d/%d\n",f,M[ar]+1,M[wa]+1,M[li],M[sc],M[sc+1],M[sc+2],(lg-lg0)&65535,(t-tk0)&65535);lg0=lg;tk0=t;la=M[ar];lw=M[wa];}
    if(play&&M[li]<ll)printf("   muere en %d (arena %d-%d)\n",f,M[ar]+1,M[wa]+1);
    if(play)ll=M[li];
    if(play&&M[li]==0&&!over){printf("GAME OVER %d puntos %02X%02X%02X\n",f,M[sc],M[sc+1],M[sc+2]);over=1;if(!cada)break;}
    if(getenv("V")&&f%200==0&&play){printf("%d adam %d,%d dir %d:",f,M[px],M[py],cur);for(int i=0;i<16;i++)if(M[et+i])printf(" [%d t%d e%d %d,%d dt%d v%d,%d]",i,M[et+i],M[es+i],M[ex+i],M[ey+i],M[A("edt")+i],(signed char)M[A("evx")+i],(signed char)M[A("evy")+i]);puts("");}
    if(getenv("BEST")&&play&&M[ar]<5&&M[gs]==1&&!M[pi]){static double bs_[6][5];double q=0;for(int i=0;i<16;i++)if(M[et+i])q+=M[es+i]==1?1:.6;for(int i=0;i<10;i++)q+=M[ba+i]*.5;for(int i=0;i<4;i++)q+=M[A("sact")+i]*.7;if(M[sh])q+=2;if(M[mi])q+=2.5;if(M[bs]&&M[bt]==1)q+=6;if(M[wa]<4&&q>bs_[M[ar]][M[wa]]){bs_[M[ar]][M[wa]]=q;shot(d,"w",M[ar]*10+M[wa]+11);}}
    if(getenv("MICHI")&&play&&M[mi]&&M[ar]<5&&M[mx]>70&&M[mx]<78)shot(d,"m",M[ar]);
    if(getenv("NUC")&&play&&M[bs]==4&&M[bt]==1&&f%40==0)shot(d,"n",f);
    {static int fin;if(M[ar]==5||(over&&cada)){fin=1;}if(fin&&cada&&f%70==0&&fin++<40)shot(d,"z",f);}
    if(cada&&f%cada==0)shot(d,"f",f);
  }
  printf("objetos:");for(int i=0;i<17;i++)printf(" %d",hist[i]);puts("");
  return 0;}
