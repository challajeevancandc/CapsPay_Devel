/**
 * This is PayTypeMapping form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.paytypemapping.PayTypeMappingForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm','CapsPay.view.common.CustomCombo'],
	xtype:'system-paytypemappingform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding:10,
	defaults:{
		xtype:'combobox',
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
	    	xtype:'customtextfield',
			fieldLabel:'Idgross Mapping',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'idgrossMapping'
		   },
	       {
			fieldLabel:'Htg Pay Code',
			anchor:'40%',
//			maxLength:20,
			name:'htgPayCode'
	       },
	       {
	    	   fieldLabel:'Work Status',
	    	   bind : {
					store : '{WorkStatusListByDistinctStatus}'
	    	   },
	    	   valueField : 'workStatusDesc',
	    	   displayField : 'workStatusDesc',
	    	   queryMode : 'local',
	    	   forceSelection : true,
	    	   anchor:'40%',
//	    	   maxLength:45,
	    	   name:'workStatusDesc'
	       },
	       {
	    	   xtype:'numberfield',
	    	   fieldLabel:'Multiplier',
	    	   anchor:'25%',
	    	   hideTrigger:true,
	    	   maxLength:5,
	    	   name:'gMult'
	       },
	       {
	    	   fieldLabel:'Day Number',
	    	   anchor:'35%',
	    	   bind : {
					store : '{dayNumberList}'
	    	   },
	    	   valueField : 'dayNumber',
	    	   displayField : 'description',
	    	   queryMode : 'local',
	    	   forceSelection : true,
	    	   name:'dayNumber'
	       },
	       {
	    	   fieldLabel:'Contract Name',
	    	   anchor:'50%',
	    	   valueField:'id',
		   		displayField:'contractName',
//		   		emptyText:'Select Contract...',
		   		reference:'gridComboItemId',
		   		listConfig : {
					minWidth : 300
				},
		   		bind:{
		   			store:'{contractList}'
		   		},
	    	   name:'contractName'
//	    		   ,
//	    	   listeners:{
//       			select:'onContractSelect'
//       		}	        		
	       },
	       {
	    	   fieldLabel:'Union Local',
	    	   anchor:'30%',
//	    	   maxLength:5,
	    	   name:'unionId'
	       },
	       {
	    	   fieldLabel:'Schedule',
	    	   anchor:'30%',
//	    	   maxLength:5,
	    	   name:'scheduleName'
	       },
	       {
	    	   fieldLabel:'Occ Code',
	    	   anchor:'33%',
//	    	   maxLength:5,
	    	   name:'occCode'
	       },
	       {
	    	   fieldLabel:'Include Gold Hrs in Weekly Gty',
	    	   anchor:'30%',
	    	   bind : {
					store : '{inclGoldHrsInWeeklyGtyList}'
	    	   },
	    	   valueField : 'inclGoldHrsInWeeklyGty',
	    	   displayField : 'description',
	    	   queryMode : 'local',
	    	   forceSelection : true,
	    	   name:'inclGoldHrsInWeeklyGty'					
	       },
	       {
	    	   xtype:'numberfield',
	    	   fieldLabel:'Sort Order',
	    	   anchor:'22%',
	    	   hideTrigger:true,
	    	   maxLength:5,
	    	   name:'sortOrder'
	       },
	       {
	    	   xtype:'customtextfield',
	    	   hideTrigger:true,
	    	   fieldLabel:'A/M Pay Type Code',
	    	   anchor:'25%',
	    	   maxLength:5,
	    	   name:'payTypeCode'
	       },
	       {
   			xtype : 'container',
   			layout : 'hbox',
   			padding : '5 5 0 0',
//   			anchor : '80%',
   			items : [ {
   				xtype : 'displayfield',
   				fieldLabel : 'Last updated By'
   			},
   			{
   				xtype : 'tbspacer',
   				width : 5
   			}, 
   			{
   				xtype : 'displayfield',
   				name : 'updateUser'
   			},
   			{
   				xtype : 'tbspacer',
   				width : 50
   			}, 
   			{
   				xtype : 'label',
   				text : ' @ '
   			}, {
   				xtype : 'tbspacer',
   				width : 5
   			}, {
   				xtype : 'displayfield',
   				fieldLabel : '',
   				name : 'updateDatetime'
   			} ]
   		}
	       ]
});