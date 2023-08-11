package com.capspay.dto.combo;

import java.util.List;

public class TrackingkeysDto {
	private String name;

	private String tk1Name;
	private String tk2Name;
	private String tk3Name;
	private String tk4Name;
	private String tk5Name;
	private String tk6Name;
	private String tk7Name;
	private String tk8Name;
	private String tk9Name;
	private String tk10Name;

	private Integer tk1Allow;
	private Integer tk2Allow;
	private Integer tk3Allow;
	private Integer tk4Allow;
	private Integer tk5Allow;
	private Integer tk6Allow;
	private Integer tk7Allow;
	private Integer tk8Allow;
	private Integer tk9Allow;
	private Integer tk10Allow;

	private Integer tk1Req;
	private Integer tk2Req;
	private Integer tk3Req;
	private Integer tk4Req;
	private Integer tk5Req;
	private Integer tk6Req;
	private Integer tk7Req;
	private Integer tk8Req;
	private Integer tk9Req;
	private Integer tk10Req;
	
	
	
    public TrackingKey getTk1() {
		return tk1;
	}
	public void setTk1(TrackingKey tk1) {
		this.tk1 = tk1;
	}
	public TrackingKey getTk2() {
		return tk2;
	}
	public void setTk2(TrackingKey tk2) {
		this.tk2 = tk2;
	}
	public TrackingKey getTk3() {
		return tk3;
	}
	public void setTk3(TrackingKey tk3) {
		this.tk3 = tk3;
	}
	public TrackingKey getTk4() {
		return tk4;
	}
	public void setTk4(TrackingKey tk4) {
		this.tk4 = tk4;
	}
	public TrackingKey getTk5() {
		return tk5;
	}
	public void setTk5(TrackingKey tk5) {
		this.tk5 = tk5;
	}
	public TrackingKey getTk6() {
		return tk6;
	}
	public void setTk6(TrackingKey tk6) {
		this.tk6 = tk6;
	}
	public TrackingKey getTk7() {
		return tk7;
	}
	public void setTk7(TrackingKey tk7) {
		this.tk7 = tk7;
	}
	public TrackingKey getTk8() {
		return tk8;
	}
	public void setTk8(TrackingKey tk8) {
		this.tk8 = tk8;
	}
	public TrackingKey getTk9() {
		return tk9;
	}
	public void setTk9(TrackingKey tk9) {
		this.tk9 = tk9;
	}
	public TrackingKey getTk10() {
		return tk10;
	}
	public void setTk10(TrackingKey tk10) {
		this.tk10 = tk10;
	}
	private	TrackingKey tk1=new TrackingKey();
	private TrackingKey tk2=new TrackingKey();
	private TrackingKey tk3=new TrackingKey();
	private TrackingKey tk4=new TrackingKey();
	private TrackingKey tk5=new TrackingKey();
	private TrackingKey tk6=new TrackingKey();
	private TrackingKey tk7=new TrackingKey();
	private TrackingKey tk8=new TrackingKey();
	private TrackingKey tk9=new TrackingKey();
	private TrackingKey tk10=new TrackingKey();

    public String getTk1Name() {
        return tk1Name;
    }
    public void setTk1Name(String tk1Name) {
        this.tk1Name = tk1Name;
        tk1.setHeader(tk1Name);
    }
    public Integer getTk1Allow() {
        return tk1Allow;
    }
    public void setTk1Allow(Integer tk1Allow) {
        this.tk1Allow = tk1Allow;
        tk1.setAllowed(tk1Allow);
    }
    public Integer getTk1Req() {
        return tk1Req;
    }
    public void setTk1Req(Integer tk1Req) {
        this.tk1Req = tk1Req;
        tk1.setRequired(tk1Req);
    }
    public String getTk2Name() {
        return tk2Name;
    }
    public void setTk2Name(String tk2Name) {
        this.tk2Name = tk2Name;
        tk2.setHeader(tk2Name);
    }
    public Integer getTk2Allow() {
        return tk2Allow;
    }
    public void setTk2Allow(Integer tk2Allow) {
        this.tk2Allow = tk2Allow;
        tk2.setAllowed(tk2Allow);
    }
    public Integer getTk2Req() {
        return tk2Req;
    }
    public void setTk2Req(Integer tk2Req) {
        this.tk2Req =  tk2Req;
        tk2.setRequired(tk2Req);
        }
    public String getTk3Name() {
        return tk3Name;
    }
    public void setTk3Name(String tk3Name) {
        this.tk3Name = tk3Name;
        tk3.setHeader(tk3Name);
    }
    public Integer getTk3Allow() {
        return tk3Allow;
    }
    public void setTk3Allow(Integer tk3Allow) {
        this.tk3Allow = tk3Allow;
        tk3.setAllowed(tk3Allow);
    }
    public Integer getTk3Req() {
        return tk3Req;
    }
    public void setTk3Req(Integer tk3Req) {
        this.tk3Req =tk3Req;
        tk3.setRequired(tk3Req);
    }
    public String getTk4Name() {
        return tk4Name;
    }
    public void setTk4Name(String tk4Name) {
        this.tk4Name = tk4Name;
        tk4.setHeader(tk4Name);
    }
    public Integer getTk4Allow() {
        return tk4Allow;
    }
    public void setTk4Allow(Integer tk4Allow) {
        this.tk4Allow = tk4Allow;
        tk4.setAllowed(tk4Allow);
    }
    public Integer getTk4Req() {
        return tk4Req;
    }
    public void setTk4Req(Integer tk4Req) {
        this.tk4Req = tk4Req;
        tk4.setRequired(tk4Req);
    }
    public String getTk5Name() {
        return tk5Name;
    }
    public void setTk5Name(String tk5Name) {
        this.tk5Name = tk5Name;
        tk5.setHeader(tk5Name);
    }
    public Integer getTk5Allow() {
        return tk5Allow;
    }
    public void setTk5Allow(Integer tk5Allow) {
        this.tk5Allow = tk5Allow;
        tk5.setAllowed(tk5Allow);
    }
    public Integer getTk5Req() {
        return tk5Req;
    }
    public void setTk5Req(Integer tk5Req) {
        this.tk5Req = tk5Req;
        tk5.setRequired(tk5Req);
    }
    public String getTk6Name() {
        return tk6Name;
    }
    public void setTk6Name(String tk6Name) {
        this.tk6Name = tk6Name;
        tk6.setHeader(tk6Name);
    }
    public Integer getTk6Allow() {
        return tk6Allow;
    }
    public void setTk6Allow(Integer tk6Allow) {
        this.tk6Allow = tk6Allow;
        tk6.setAllowed(tk6Allow);
    }
    public Integer getTk6Req() {
        return tk6Req;
    }
    public void setTk6Req(Integer tk6Req) {
        this.tk6Req = tk6Req;
        tk6.setRequired(tk6Req);
    }
    public String getTk7Name() {
        return tk7Name;
    }
    public void setTk7Name(String tk7Name) {
        this.tk7Name = tk7Name;
        tk7.setHeader(tk7Name);
    }
    public Integer getTk7Allow() {
        return tk7Allow;
    }
    public void setTk7Allow(Integer tk7Allow) {
        this.tk7Allow = tk7Allow;
        tk7.setAllowed(tk7Allow);
    }
    public Integer getTk7Req() {
        return tk7Req;
    }
    public void setTk7Req(Integer tk7Req) {
        this.tk7Req = tk7Req;
        tk7.setRequired(tk7Req);
    }
    public String getTk8Name() {
        return tk8Name;
    }
    public void setTk8Name(String tk8Name) {
        this.tk8Name = tk8Name;
        tk8.setHeader(tk8Name);
    }
    public Integer getTk8Allow() {
        return tk8Allow;
    }
    public void setTk8Allow(Integer tk8Allow) {
        this.tk8Allow = tk8Allow;
        tk8.setAllowed(tk8Allow);
    }
    public Integer getTk8Req() {
        return tk8Req;
    }
    public void setTk8Req(Integer tk8Req) {
        this.tk8Req = tk8Req;
        tk8.setRequired(tk8Req);
    }
    public String getTk9Name() {
        return tk9Name;
    }
    public void setTk9Name(String tk9Name) {
        this.tk9Name = tk9Name;
        tk9.setHeader(tk9Name);
    }
    public Integer getTk9Allow() {
        return tk9Allow;
    }
    public void setTk9Allow(Integer tk9Allow) {
        this.tk9Allow = tk9Allow;
        tk9.setAllowed(tk9Allow);
    }
    public Integer getTk9Req() {
        return tk9Req;
    }
    public void setTk9Req(Integer tk9Req) {
        this.tk9Req =tk9Req;
        tk9.setRequired(tk9Req);
    }
  
	
	public String getTk10Name() {
        return tk10Name;
    }
    public void setTk10Name(String tk10Name) {
        this.tk10Name = tk10Name;
        tk10.setHeader(tk10Name);
    }
    public Integer getTk10Allow() {
        return tk10Allow;
    }
    public void setTk10Allow(Integer tk10Allow) {
        this.tk10Allow = tk10Allow;
        tk10.setAllowed(tk10Allow);
    }
    public Integer getTk10Req() {
        return tk10Req;
    }
    public void setTk10Req(Integer tk10Req) {
        this.tk10Req =tk10Req;
        tk10.setRequired(tk10Req);
    }
    public String getName() {
		return name;
	}
	public void setName(String name) {
		this.name = name;
		tk1.setName(name);
		tk2.setName(name);
		tk3.setName(name);
		tk4.setName(name);
		tk5.setName(name);
		tk6.setName(name);
		tk7.setName(name);
		tk8.setName(name);
		tk9.setName(name);
		tk10.setName(name);
	}

  
}
