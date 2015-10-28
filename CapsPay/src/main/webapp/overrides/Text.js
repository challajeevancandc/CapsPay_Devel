Ext.define('Ext.overrides.form.field.Text', {
    override: 'Ext.form.field.Text',

    
		initComponent : function() {
			var me = this;
			me.callParent();
			if (me.allowBlank === false) {
				me.afterLabelTextTpl = "<span class='required-cls'>*</span>";
			}
		}
	
});