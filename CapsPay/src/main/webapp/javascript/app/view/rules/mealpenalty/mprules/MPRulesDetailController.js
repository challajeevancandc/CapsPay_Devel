/*
 * meal penalty rule view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.rules.mealpenalty.mprules.MPRulesDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.mpruledetailctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
