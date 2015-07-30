/**
* view controller of MonthlyWageCount view
* @author svangara
*/

Ext.define('CapsPay.view.inquiry.monthlywagecount.MonthlyWageCountController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.inquiry-monthlywagecount-viewctrl',

    // for disable and enable date field when checkbox is checked and unchecked
    onWorkDateBtnClick : function(checkbox, newValue, oldValue, eOpts){
    	//open tax type search window
    	if(newValue){
    		this.lookupReference('fromWorkDate').disable();
    		this.lookupReference('toWorkDate').disable();
    	}
    	else{
    		this.lookupReference('fromWorkDate').enable();
    		this.lookupReference('toWorkDate').enable();
    	}
    },
    onCheckDateBtnClick : function(checkbox, newValue, oldValue, eOpts){
    	//open tax type search window
    	if(newValue){
    		this.lookupReference('fromCheckDate').disable();
    		this.lookupReference('toCheckDate').disable();
    	}
    	else{
    		this.lookupReference('fromCheckDate').enable();
    		this.lookupReference('toCheckDate').enable();
    	}
    }
});
