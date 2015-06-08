/**
 * This is ExpDefinition form
 * @author svangara
 */

Ext.define('CapsPay.view.system.expdefinitions.ExpDefinitionForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm','CapsPay.view.common.CommonCombo'],
	xtype:'expdefinitionform',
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
			fieldLabel:'IdexpenseDefinition',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'IdexpenseDefinition'
		   },
	       {
			fieldLabel:'Expense Code',
			anchor:'25%',
			maxLength:15,
			name:'ExpenseCode'
	       },
	       {
	    	   fieldLabel:'Expense Name',
	    	   anchor:'50%',
	    	   maxLength:45,
	    	   name:'ExpenseName'
	       },
	       {
	    	   xtype:'textarea',
	    	   fieldLabel:'Expense Description',
	    	   anchor:'60%',
	    	   name:'ExpenseDescription'
	       },
	       {
	    	   fieldLabel:'Am Pay Code',
	    	   anchor:'25%',
	    	   maxLength:40,
	    	   name:'AmPayCode'
	       },
	       {
	    	   xtype:'numberfield',
	    	   fieldLabel:'Scale Rate',
	    	   anchor:'30%',
	    	   hideTrigger:true,
	    	   maxLength:9,
	    	   name:'ScaleRate'
	       },
	       {
	    	   xtype:'fieldcontainer',
	    	   anchor:'80%',
	    	   layout:'hbox',
	    	   items:[
	    	          {
			    		   xtype:'checkbox',
			    		   fieldLabel:'Taxable',
			    		   labelWidth:150,
//			    		   width:'40%',
			    		   name:'Taxable'
	    	          },
	    	          {
		    	          xtype:'checkbox',
		    	          fieldLabel:'Can Pay Expense on a Seperate Check',
//		    	          width:'25%',
		    	          padding:'0 0 0 40px',
		    	          labelWidth:240,
//		    	          maxLength:8,
		    	          name:'PaySepCheck'
	    	          }
	    	          ]
	       },
	       {
	    	   xtype:'checkbox',
	    	   fieldLabel:'Fringeable',
//	    	   anchor:'40%',
	    	   name:'Fringeable'
	       },
	       {
	    	   xtype:'fieldcontainer',
	    	   anchor:'80%',
	    	   layout:'hbox',
	    	   items:[
	    	          {
			    		   xtype:'combobox',
			    		   fieldLabel:'Contract',
			    		   labelWidth:150,
			    		   width:'40%',
			    		   name:'contractName'
	    	          },
	    	          {
		    	          xtype:'numberfield',
		    	          fieldLabel:'Contract Scale Rate',
		    	          width:'30%',
		    	          padding:'0 0 0 20px',
		    	          labelWidth:130,
		    	          hideTrigger:true,
		    	          maxLength:9,
		    	          name:'ContractScaleRate'
	    	          }
	    	          ]
	       },
	       ]
});