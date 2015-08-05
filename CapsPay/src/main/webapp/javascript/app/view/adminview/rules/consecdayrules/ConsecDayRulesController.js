/**
 * ConsecDayRules view controller
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-consecdayrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
