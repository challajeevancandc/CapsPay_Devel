/**
 * Put all override into this file
 * 
 * @author kshahu
 */

Ext.define('CapsPay.util.Overrides',
	{
		singleton : true,
		constructor : function() {
		// override to add red asterisk symbol to indicate
		// required field
		Ext.override(Ext.form.field.Text,
			{
				initComponent : function() {
					var me = this;
					me.callParent();
					if (me.allowBlank === false) {
						me.afterLabelTextTpl = "<span class='required-cls'>*</span>";
					}
				}
			});
		//End
		}
	})