Ext.define('CapsPay.view.common.CustomTextField',{
	extend:'Ext.form.TextField',
	xtype:'customtextfield',
	fieldStyle: {textTransform: 'uppercase'},
	enableKeyEvents:true,

	listeners: {
        blur: function (obj) {
        	if (obj && obj.getValue()) {
        		obj.setRawValue(obj.getValue().toUpperCase());
        	}
        }
     }
});