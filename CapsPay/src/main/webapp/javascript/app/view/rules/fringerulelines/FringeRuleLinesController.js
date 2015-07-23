/**
 * Admin's rules - Fringe Rule Lines view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.rules.fringerulelines.FringeRuleLinesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringerulelines-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	requires : ['CapsPay.view.rules.fringerulelines.VendorSearchWin'],
	onFindVendorBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.rules.fringerulelines.VendorSearchWin');
    }

});
