/**
 * overtime rule assignment  view controller
 * @author kshahu
 * 
 * */

Ext.define('CapsPay.view.rules.overtime.assignment.RuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.otruleassignmentctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
