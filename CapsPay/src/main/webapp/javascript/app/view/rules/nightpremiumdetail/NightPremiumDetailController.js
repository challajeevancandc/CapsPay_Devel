/**
 * Admin's rules - Night Premium detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.rules.nightpremiumdetail.NightPremiumDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-nightpremiumdetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
