Ext.define('CapsPay.view.common.CustomTextArea',{
	extend:'Ext.form.TextArea',
	xtype:'customtextarea',
	enableKeyEvents:true,
	fieldStyle: {textTransform: 'uppercase'},
	
	listeners: {
        change: function (obj, newValue) {
            obj.setRawValue(newValue.toUpperCase());
        }
     }
});