// override to remove the warning for fieldcontainer
Ext.define('Ext.overrides.form.FieldContainer', {
	override: 'Ext.form.FieldContainer',
	compatibility: ['6.0.0'],
	initRenderData: function() {
		var me = this,
		data = me.callSuper();
		data.containerElCls = me.containerElCls;
		data = Ext.applyIf(data, me.getLabelableRenderData());
		data.tipAnchorTarget = me.id + '-containerEl';
		return data;
	}
});

//End  fieldcontainer