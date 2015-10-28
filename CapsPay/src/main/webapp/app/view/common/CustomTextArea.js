Ext.define('CapsPay.view.common.CustomTextArea',{
	extend:'Ext.form.TextArea',
	xtype:'customtextarea',
	enableKeyEvents:true,
	onKeyUp: function (e,o){
        var value = this.getValue().toUpperCase();
        this.setValue(value);
        this.fireEvent('keyup', this, e);
    }
});