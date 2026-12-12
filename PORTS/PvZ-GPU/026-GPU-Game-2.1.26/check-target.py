from pathlib import Path
base=Path('check-vertices.py').read_text()
exec(base[:base.index('code+=r'+chr(39)*3)])
code+=part('struct Target21','static Target21 target21')+part('static void MakeOrthoMatrix','static void CopyImageToTexture8888')
code+=base[base.index('int main(){'):base.index(' auto pr=')].replace('WIDTH,64,EGL_HEIGHT,64','WIDTH,640,EGL_HEIGHT,480')
code+=base[base.index(' auto pr='):base.index(' attach(GL_VERTEX_SHADER')]
shader=part('static constexpr const char *SHADER_CODE','static GLuint shaderCompile').split('DELIMITER(')[1].split(')DELIMITER')[0]
for stage,defs in [('VERTEX','#define VERT_IN attribute'),('FRAGMENT','precision mediump float;\n#define TEX2D texture2D\n#define FRAG_OUT gl_FragColor')]:
 code+=' attach(GL_'+stage+'_SHADER,R"src(#define '+stage+'\n#define V2F varying\n'+defs+'\n'+shader+')src");\n'
code+=r'''
 glBindAttribLocation(pr,0,"a_position");glBindAttribLocation(pr,1,"a_color");glBindAttribLocation(pr,2,"a_uv");
 glLinkProgram(pr);glUseProgram(pr);
 gUfUseTexture=glGetUniformLocation(pr,"u_useTexture");gUfClampUvEnabled=glGetUniformLocation(pr,"u_clampUvEnabled");gUfMixedBlend=glGetUniformLocation(pr,"u_mixedBlend");
 float ortho[16];MakeOrthoMatrix(0,800,600,0,-10,10,ortho);
 glUniformMatrix4fv(glGetUniformLocation(pr,"u_viewProj"),1,GL_FALSE,ortho);
 setenv("PVZ_VERTEX_MODE","client",1);gVertices.resize(MAX_VERTICES);setup();
 for (int width:{320,400,480,640,800,99999}){
  Target21 target;
  target.setup(width);
  assert(bool(target.fbo)==(width!=640 && width!=99999));
  if(!target.fbo)continue;
  for(int frame=0;frame<2;frame++){
   target.scene();glClearColor(1,0,0,1);glClear(GL_COLOR_BUFFER_BIT);
   glEnable(GL_SCISSOR_TEST);glScissor(0,0,width/2,width*3/8);glClearColor(0,1,0,1);glClear(GL_COLOR_BUFFER_BIT);glDisable(GL_SCISSOR_TEST);
   target.present(800,600);
   unsigned char p[4];
   for(int x:{80,560}) for(int y:{60,420}){
    glReadPixels(x,y,1,1,GL_RGBA,GL_UNSIGNED_BYTE,p);
    assert(p[x==80&&y==60?1:0]>245);
   }
   assert(glGetError()==GL_NO_ERROR);
  }
  glDeleteFramebuffers(1,&target.fbo);glDeleteTextures(1,&target.texture);
 }
 puts("PASS direct, scaled corners, Y orientation, repeated frames and fallback");
}
'''
exec(base[base.index("prefix="):])
