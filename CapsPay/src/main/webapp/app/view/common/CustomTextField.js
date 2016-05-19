Ext.define('CapsPay.view.common.CustomTextField',{
	extend:'Ext.form.TextField',
	xtype:'customtextfield',
	fieldStyle: {textTransform: 'uppercase'},
	enableKeyEvents:true,

	listeners: {
        change: function (obj, newValue) {
            obj.setRawValue(newValue.toUpperCase());
        }
     }
});