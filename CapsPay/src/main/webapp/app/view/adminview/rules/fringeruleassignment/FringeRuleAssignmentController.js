/**
 * Admin's rules - Fringe Rule Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringeruleassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
