Ext.define('CapsPay.view.common.CustomTextField',{
	extend:'Ext.form.TextField',
	xtype:'customtextfield',
	enableKeyEvents:true,
	onKeyUp: function (e,o){
        var value = this.getValue().toUpperCase();
        this.setValue(value);
        this.fireEvent('keyup', this, e);
    }
});