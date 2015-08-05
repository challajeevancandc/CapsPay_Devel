/**
 * Admin's rules - Change Of Day view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.changeofday.ChangeOfDayController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-changeofday-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
