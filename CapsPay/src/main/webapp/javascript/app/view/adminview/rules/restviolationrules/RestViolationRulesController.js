/**
 * Admin's rules - Rest Violation Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-restviolationrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
