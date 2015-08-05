/*
 * Meal Penalty rule assignment  view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-mpruleassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
