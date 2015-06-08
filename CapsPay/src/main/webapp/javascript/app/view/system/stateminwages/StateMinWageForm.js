/**
 * this is the State Min Wage form of detail view
 * @author svangara
 */

Ext.define('CapsPay.view.system.stateminwages.StateMinWageForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm'],
	xtype:'stateminwageform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding:10,
     defaults:{
    	xtype:'textfield',
    	layout:'anchor'
     },
     items:[
			{
				fieldLabel:'Idstate Min Wage',
				maxLength:45,
				anchor:'10%',
				hidden:true,
				name:'IdstateMinWage'
			},
            {
				xtype:'combobox',
            	fieldLabel:'State Code',
            	anchor:'20%',
            	name:'StateCode'
            },
            {
            	xtype:'combobox',
            	fieldLabel:'Location',
            	anchor:'30%',
            	name:'LocCode'
            },
            {
            	xtype:'numberfield',
            	fieldLabel:'Min Wage',
            	hideTrigger:true,
            	maxLength:9,
            	anchor:'25%',
            	name:'MinWage'
            },
            {
            	xtype:'datefield',
            	fieldLabel:'Effective Date',
            	anchor:'30%',
            	name:'EffectiveDate'
            }
            ]
	
});