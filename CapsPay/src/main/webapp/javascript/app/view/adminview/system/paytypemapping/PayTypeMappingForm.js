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
	bodyPadding : '5 10 5 10',
	defaults:{
		xtype : 'combo',
		selectOnFocus : true,
		layout:'anchor'//,
		//maxWidth :400,
		//labelWidth:150
	},
	fieldDefaults: {
       // msgTarget: 'side',
		maxWidth : 500,
        anchor:'100%',
        labelWidth:200,
        labelSeparator : ''
    },
	items:[
	       {
	    	xtype:'customtextfield',
			fieldLabel:'Idgross Mapping',
			maxLength:15,
			hidden:true,
			name:'idgrossMapping'
		   },
	       {
			fieldLabel:'Htg Pay Code',
			allowBlank : false,
			//anchor:'40%',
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
	    	   //anchor:'40%',
//	    	   maxLength:45,
	    	   name:'workStatusDesc'
	       },
	       {
	    	   xtype:'numberfield',
	    	   fieldLabel:'Multiplier',
	    	   allowBlank : false,
	    	   //anchor:'25%',
	    	   maxWidth : 250,
	    	   hideTrigger:true,
	    	   maxLength:5,
	    	   name:'gMult'
	       },
	       {
	    	   fieldLabel:'Day Number',
	    	   //anchor:'35%',
	    	   maxWidth : 350,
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
	    	   //anchor:'50%',
	    	    valueField:'id',
		   		displayField:'contractName',
		   		queryMode : 'local',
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
	    	   maxWidth : 350,
	    	  // anchor:'30%',
//	    	   maxLength:5,
	    	   name:'unionId'
	       },
	       {
	    	   fieldLabel:'Schedule',
	    	   maxWidth : 350,
	    	  // anchor:'30%',
//	    	   maxLength:5,
	    	   name:'scheduleName'
	       },
	       {
	    	   fieldLabel:'Occ Code',
	    	  // anchor:'33%',
//	    	   maxLength:5,
	    	   name:'occCode'
	       },
	       {
	    	   fieldLabel:'Include Gold Hrs in Weekly Gty',
	    	   //anchor:'30%',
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
	    	  // anchor:'22%',
	    	   maxWidth : 250,
	    	   allowBlank : false,
	    	   hideTrigger:true,
	    	   maxLength:5,
	    	   name:'sortOrder'
	       },
	       {
	    	   xtype:'customtextfield',
	    	   hideTrigger:true,
	    	   fieldLabel:'A/M Pay Type Code',
	    	   allowBlank : false,
	    	   maxWidth : 250,
	    	   maxLength:5,
	    	   name:'payTypeCode'
	       },
	       {
	   		xtype : 'container',
	   		layout : 'hbox',
	   		padding : '5 5 0 0',
	   		defualts:{
	   			labelSeparator : '',
	   		},
	   		items : [ {
	   			xtype : 'displayfield',
	   			labelWidth : 200,
	   			fieldLabel : 'Last updated By'
	   		},{
	   			xtype : 'displayfield',
	   			name : 'updateUser'
	   		},  {
	   			xtype : 'displayfield',
	   			labelSeparator : '',
	   			margin : '0 0 0 10',
	   			labelWidth : 15,
	   			fieldLabel : ' @ '
	   		}, {
	   			xtype : 'displayfield',
	   			margin : '0 0 0 10',
	   			name : 'updateDatetime'
	   		} ]
	   	}
	       ]
});