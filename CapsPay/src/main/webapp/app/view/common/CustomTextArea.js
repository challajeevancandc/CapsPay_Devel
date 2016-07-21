Ext.define('CapsPay.view.common.CustomTextArea',{
	extend:'Ext.form.TextArea',
	xtype:'customtextarea',
	enableKeyEvents:true,
	fieldStyle: {textTransform: 'uppercase'},
	
	listeners: {
        blur: function (obj) {
        	if (obj && obj.getValue()) {
        		obj.setRawValue(obj.getValue().toUpperCase());
        	}
        }
     }
});