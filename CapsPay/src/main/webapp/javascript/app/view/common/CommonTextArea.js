Ext.define('CapsPay.view.common.CommonTextArea',{
	extend:'Ext.form.TextArea',
	xtype:'commontextarea',
	enableKeyEvents:true,
	onKeyUp: function (e,o){
        var value = this.getValue().toUpperCase();
        this.setValue(value);
        this.fireEvent('keyup', this, e);
    }
});