/*
 * Header Section view controller
 */
Ext.define('CapsPay.view.header.HeaderController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.headerctrl',
    //Log off button code
    onLogOffBtnClick:function(btn, event,eOpts){
    	 Ext.Msg.alert('Log Off', btn.getText());
    },
   //Help button code
    onHelpBtnClick:function(btn, event,eOpts){
   	     Ext.Msg.alert('Help', btn.getText());
	},
	 //EOR Selection Code
	onEORSelection:function(cmb, record,eOpts){
	  	 Ext.Msg.alert('EOR', cmb.getRawValue());
	},
	 //Client Selection Code
	onClientChange:function(field,newVal,oldVal,eOpts){
	 	 Ext.Msg.alert('Client', newVal);
	},
	//Project Selection Code
	onProjectChange:function(field,newVal,oldVal,eOpts){
		 Ext.Msg.alert('Project', newVal);
	},
	//Batch Selection Code
	onBatchSelectionChange:function(cycleBtn, activeItem){
		 Ext.Msg.alert('Batch Selection', activeItem.text);
	},
	//Batch Value Change Code
	onBatchChange:function(field,newVal,oldVal,eOpts){
		 Ext.Msg.alert('Batch', newVal);
	},
	initViewModel:function(viewModel){
		//setting the EOR COMBO default value(header section) on initialization of view model(header view model)
		this.lookupReference('eorListCmb').setValue(viewModel.getStore('eorList').first().data.id);
		
	}
});
