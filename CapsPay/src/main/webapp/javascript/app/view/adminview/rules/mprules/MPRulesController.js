/*
 * meal penalty rule view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-mprules-viewctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
