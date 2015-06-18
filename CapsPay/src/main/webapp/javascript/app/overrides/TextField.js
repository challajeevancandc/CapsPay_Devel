Ext.define('CapsPay.overrides.TextField',{
	override:'Ext.form.TextField',
	enableKeyEvents:true,
	onKeyUp: function (e,o){
        var value = this.getValue().toUpperCase();
        this.setValue(value);
        this.fireEvent('keyup', this, e);
    }
});