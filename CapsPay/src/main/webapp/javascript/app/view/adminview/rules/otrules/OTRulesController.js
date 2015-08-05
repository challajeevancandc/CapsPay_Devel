/**
 * overtime rule view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.otrules.OTRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
