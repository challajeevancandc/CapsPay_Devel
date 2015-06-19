Ext.define('CapsPay.view.common.CommonTextField',{
	extend:'Ext.form.TextField',
	xtype:'commontextfield',
	enableKeyEvents:true,
	onKeyUp: function (e,o){
        var value = this.getValue().toUpperCase();
        this.setValue(value);
        this.fireEvent('keyup', this, e);
    }
});