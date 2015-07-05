/*
 * Meal Penalty rule assignment  view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.rules.mealpenalty.assignment.MPAssignmentController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.mpassignmentctrl',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
		});
