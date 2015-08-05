/**
 * overtime rule assignment  view controller
 * @author kshahu
 * 
 * */

Ext.define('CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otruleassignment-viewctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
