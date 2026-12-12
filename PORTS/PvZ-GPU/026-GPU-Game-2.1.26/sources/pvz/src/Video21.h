#pragma once
#include <SDL.h>
#include <string>
#include <cstdio>
#include <cerrno>
struct Video21 { int vsync=1, width=640; };
inline Video21 Parse21(const std::string& path) {
    Video21 v;
    FILE *f=std::fopen(path.c_str(),"rb");
    if (!f) {
        if (errno==ENOENT && (f=std::fopen(path.c_str(),"wx"))) {
            std::fputs("[Video]\nVSync=1\nRenderWidth=640\n",f);
            std::fclose(f);
        }
        return v;
    }
    bool video=true;
    char buf[512];
    while (std::fgets(buf,sizeof(buf),f)) {
        std::string line(buf);
        if(line.compare(0,3,"\xEF\xBB\xBF")==0) line.erase(0,3);
        line=line.substr(0,line.find_first_of(";#"));
        auto trim=[](std::string s){
            s.erase(0,s.find_first_not_of(" \r\n\t"));
            s.erase(s.find_last_not_of(" \r\n\t")+1);
            return s;
        };
        line=trim(line);
        if(line.empty()) continue;
        if(line[0]=='['){video=line=="[Video]";continue;}
        auto i=line.find('=');
        if(!video || i==std::string::npos) continue;
        auto key=trim(line.substr(0,i)), val=trim(line.substr(i+1));
        if(key=="VSync") v.vsync=val=="0"?0:1;
        if(key=="RenderWidth") {
            v.width=640;
            for(int w:{320,400,480,640,800}) if(val==std::to_string(w)) v.width=w;
        }
    }
    std::fclose(f);
    return v;
}
inline const Video21& Settings21(){
    static const Video21 config=[](){
        char *base=SDL_GetBasePath();
        std::string path=base?base:"";
        SDL_free(base);
        return Parse21(path+"config.ini");
    }();
    return config;
}
