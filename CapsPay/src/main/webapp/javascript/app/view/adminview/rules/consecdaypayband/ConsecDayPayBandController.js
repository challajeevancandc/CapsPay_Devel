/**
 * Consec Day Pay Band view controller
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBandController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-consecdaypayband-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
