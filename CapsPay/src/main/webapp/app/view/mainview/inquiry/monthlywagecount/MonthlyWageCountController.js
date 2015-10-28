/**
* view controller of MonthlyWageCount view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCountController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias : 'controller.inquiry-monthlywagecount-viewctrl',
    	onWorkDateChange : function(field,newVal,oldVal,eOpts){
    		if(!field.getValue()){
    			this.lookupReference('fromWorkDate').setValue(new Date());
        		this.lookupReference('toWorkDate').setValue(new Date());
    		}else{
    			this.lookupReference('fromWorkDate').setValue('');
        		this.lookupReference('toWorkDate').setValue('');
    		}
    		
    	},
    	onCheckDateChange : function(field,newVal,oldVal,eOpts){
    		if(!field.getValue()){
    			this.lookupReference('fromCheckDate').setValue(new Date());
        		this.lookupReference('toCheckDate').setValue(new Date());
    		}else{
    			this.lookupReference('fromCheckDate').setValue('');
        		this.lookupReference('toCheckDate').setValue('');
    		}
    		
    	},
    	onClearBtnClick : function(btn){
    		this.lookupReference('cbCheckDate').setValue(true);
    		this.lookupReference('cbWorkDate').setValue(true);
    	}
});
