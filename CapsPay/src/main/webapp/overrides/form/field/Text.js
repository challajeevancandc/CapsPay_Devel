// Function to format a SSN
Ext.apply(Ext.util.Format, {
    ssn: function (value) {
        var ssn = value.replace(/\./g, '').replace(/-/g, '').replace(/[^0-9]/g, '');
        
        if (ssn) {
            if (ssn.length >= 6) {
              return ssn.substr(0, 3) + '-' + ssn.substr(3, 2) + '-'+ ssn.substr(5, 4) ;
            } else if(ssn.length >= 3 && ssn.length < 6) {
              return ssn.substr(0, 3) + '-' + ssn.substr(3, 3);
            } 
        }		
        
        return value;
    },
    phoneNumber: function(value) {
		var phoneNumber = value.replace(/\./g, '').replace(/-/g, '').replace(/[^0-9]/g, '');
		
		if (Ext.isEmpty(phoneNumber)) return value;
		if (phoneNumber.length >= 10) {
			return '(' + phoneNumber.substr(0, 3) + ') ' + phoneNumber.substr(3, 3) + '-' + phoneNumber.substr(6, 4);	
		} else if (phoneNumber.length >= 6 && phoneNumber.length < 10) {
			return '(' + phoneNumber.substr(0, 3) + ') ' + phoneNumber.substr(3, 3) + '-' + phoneNumber.substr(6, 4);
		} else if (phoneNumber.length >= 3 && phoneNumber.length < 6) {
			return '(' + phoneNumber.substr(0, 3) + ') ' + phoneNumber.substr(3, 3);
		} else if (phoneNumber.length >= 1 && phoneNumber.length < 3) {
			return '(' + phoneNumber.substr(0, 3);
		}
		return value;		
    },
    feinNumber: function(value) {
		var feinNumber = value.replace(/\./g, '').replace(/-/g, '').replace(/[^0-9]/g, '');
		
		if (feinNumber != '' && feinNumber.length >= 2) {
			return feinNumber.substr(0, 2) + '-' + feinNumber.substr(2, 7);	
		} 
		
		return value;		
    },
    faxNumber: function(value) {
		var faxNumber = value.replace(/\./g, '').replace(/-/g, '').replace(/[^0-9]/g, '');
		
		if (Ext.isEmpty(faxNumber)) return value;
		if (faxNumber.length >= 10) {
			return faxNumber.substr(0, 3) + '-' + faxNumber.substr(3, 3) + '-' + faxNumber.substr(6, 4);	
		} else if (faxNumber.length >= 6 && faxNumber.length < 10) {
			return faxNumber.substr(0, 3) + '-' + faxNumber.substr(3, 3) + '-' + faxNumber.substr(6, 4);
		} else if (faxNumber.length >= 3 && faxNumber.length < 6) {
			return faxNumber.substr(0, 3) + '-' + faxNumber.substr(3, 3);
		} else if (faxNumber.length >= 1 && faxNumber.length < 3) {
			return faxNumber.substr(0, 3);
		}
		return value;		
    },
    allowNumeric: function (value) {
        var allowNumeric = value.replace(/\./g, '').replace(/-/g, '').replace(/[^0-9]/g, '');
      
        return value;
    }
});

Ext.namespace('Ext.ux.plugin');
// Plugin to format a SSN on value change
Ext.ux.plugin.FormatSSN = Ext.extend(Ext.form.TextField, {
    init: function (c) {
        c.on('change', this.onChange, this);
        c.on('focus', this.onChange, this);
        c.on('blur', this.onChange, this);
    },
    onChange: function (c) {
        c.setValue(Ext.util.Format.ssn(c.getValue()));
    }
});

Ext.ux.plugin.FormatPhone = Ext.extend(Ext.form.TextField, {
    init: function (c) {
        c.on('change', this.onChange, this);
    },
    onChange: function (c) {
        c.setValue(Ext.util.Format.phoneNumber(c.getValue()));
    }
});

Ext.ux.plugin.FormatFEIN = Ext.extend(Ext.form.TextField, {
    init: function (c) {
        c.on('change', this.onChange, this);
        c.on('focus', this.onChange, this);
    },
    onChange: function (c) {
        c.setValue(Ext.util.Format.feinNumber(c.getValue()));
    }
});

Ext.ux.plugin.FormatFax = Ext.extend(Ext.form.TextField, {
    init: function (c) {
        c.on('change', this.onChange, this);
    },
    onChange: function (c) {
        c.setValue(Ext.util.Format.faxNumber(c.getValue()));
    }
});

Ext.ux.plugin.FormatAllowNumeric = Ext.extend(Ext.form.TextField, {
    init: function (c) {
        c.on('change', this.onChange, this);
        c.on('focus', this.onChange, this);
        c.on('blur', this.onChange, this);
    },
    onChange: function (c) {
        c.setValue(Ext.util.Format.allowNumeric(c.getValue()));
    }
});

Ext.define('Ext.overrides.form.field.Text', {
    override: 'Ext.form.field.Text',
		initComponent : function() {
			var me = this;
			me.callParent();
			if (me.allowBlank === false) {
				me.afterLabelTextTpl = "<span class='required-cls'>*</span>";
			}
			if (me.maskType) {
				me.plugins = me.plugins || [];
				switch(me.maskType) {
				case 'ssn': 					
					me.plugins.push(new Ext.ux.plugin.FormatSSN());
					me.emptyText = '___-__-____';
					me.maxLength = 11;
					me.enforceMaxLength = true;
					//me.maskRe = /[+0-9]/;
					break;
				case 'phone':
					me.plugins.push(new Ext.ux.plugin.FormatPhone())
					me.emptyText = '(___) ___-____';
					me.maxLength = 14;
					me.enforceMaxLength = true;
					break;
				case 'fein':
					me.plugins.push(new Ext.ux.plugin.FormatFEIN());
					me.emptyText = '__-______';
					me.maxLength = 10;
					me.enforceMaxLength = true;
					break;
				case 'fax':
					me.plugins.push(new Ext.ux.plugin.FormatFax());
					me.emptyText = '___-___-____';
					me.maxLength = 12;
					me.enforceMaxLength = true;
					break;
				case 'allowNumeric':
					me.plugins.push(new Ext.ux.plugin.FormatAllowNumeric());
					me.emptyText = '';
					me.maxLength = 20;
					me.enforceMaxLength = true;
					break;
				}
			}
		},
		getRawValue: function() {
	    	var me = this,
	            v = me.callParent();
	        if (v === me.emptyText && me.valueContainsPlaceholder) {
	            v = '';
	        }
	        if (!Ext.isEmpty(me.maskType)) {
	        	v = v.replace(/\./g, '').replace(/-/g, '').replace(/[^0-9]/g, '');
	        }	        		
	        
	        return v;
		}
});