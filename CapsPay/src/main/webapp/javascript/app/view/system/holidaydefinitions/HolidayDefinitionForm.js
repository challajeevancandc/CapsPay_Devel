/**
 * This is HolidayDefinition form
 * @author svangara
 */

Ext.define('CapsPay.view.system.holidaydefinitions.HolidayDefinitionForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm','CapsPay.view.common.CommonCombo'],
	xtype:'holidaydefinitionform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding:10,
	defaults:{
		xtype:'textfield',
		layout:'anchor',
		labelWidth:150
	},
	fieldDefaults: {
        msgTarget: 'side',
        anchor:'100%',
//        labelStyle: 'font-weight:bold'
    },
	items:[
	       {
			fieldLabel:'Idholiday Def',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'id'
		   },
		   {
				fieldLabel:'Deleted',
				anchor:'40%',
				maxLength:15,
				hidden:true,
				value:'0',
				name:'deleted'
			   },
			   {
					fieldLabel:'Update Count',
					anchor:'40%',
					maxLength:15,
					hidden:true,
					value:'0',
					name:'updateCount'
				   },
	       {
			fieldLabel:'Holiday Code',
			anchor:'25%',
			maxLength:20,
			name:'holidayCode'
	       },
	       {
	    	   xtype:'textarea',
	    	   fieldLabel:'Holiday Name',
	    	   anchor:'50%',
//	    	   maxLength:45,
	    	   name:'holidayName'
	       },
	       {
	    	   fieldLabel:'Holiday Order',
	    	   anchor:'25%',
	    	   maxLength:5,
	    	   name:'holidayOrder'
	       },
	       {
	    	   fieldLabel:'Holiday Group',
	    	   anchor:'25%',
	    	   maxLength:5,
	    	   name:'holidayGroup'
	       }
	       ]
});