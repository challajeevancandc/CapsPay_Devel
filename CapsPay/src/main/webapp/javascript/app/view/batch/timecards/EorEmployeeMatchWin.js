/**
 * Eor employee Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.batch.timecards.EorEmployeeMatchWin', {
	extend : 'Ext.window.Window',
	requires:['CapsPay.view.batch.timecards.EorEmployeeMatchWinController','CapsPay.view.batch.timecards.EorEmployeeMatchWinModel'],
	controller:'batch-employeematchwin-viewctrl',
	viewModel:{
		type:'batch-employeematchwin-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 800,
	height : 600,
	title : 'Eor Employee Match',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ 
	          {
		xtype : 'grid',
		reference:'employeeWithNoEorEmployeeMatchGrid',
		flex : 1,
		autoScroll : true,
	    title : 'Employees with no EorEmployee match',
		columns : [ {
			text : 'Last Name',
			dataIndex : 'lastName',
			minWidth : 150,
			flex:1
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			minWidth : 150
		}],
		bind : {
			store : '{employeesWithNoEorEmployeeMatchList}'
		}
	},
	 {
		xtype : 'grid',
		reference:'possibleEorEmployeeMatchGrid',
		flex : 1,
		autoScroll : true,
	    title : 'Possible EorEmployee matches',
	    tbar:[
	          {
	        	  xtype:'checkbox',
	        	  name :'eorEmployeeMatch',
	        	  reference:'cbFirstName'
	          },
	          {
	        	  xtype:'customtextfield',
	        	  fieldLabel:'First Name',
	        	  labelWidth:70,
	        	  width:'25%',
	        	  bind: {
	                  disabled: '{!cbFirstName.checked}'
	              },
	        	  reference:'tfFirstName'
	          },{
	        	  xtype:'tbseparator'
	          },
	          {
	        	  xtype:'checkbox',
	        	  name :'eorEmployeeMatch',
	        	  reference:'cbLastName'
	          },
	          {
	        	  xtype:'customtextfield',
	        	  fieldLabel:'Last Name',
	        	  labelWidth:70,
	        	  width:'25%',
	        	  bind: {
	                  disabled: '{!cbLastName.checked}'
	              },
	        	  reference:'tfLastName'
	          },{
	        	  xtype:'tbseparator'
	          },
	          {
	        	  xtype:'checkbox',
	        	  checked :true,
	        	  name :'eorEmployeeMatch',
	        	  reference:'cbSsn'
	          },
	          {
	        	  xtype:'customtextfield',
	        	  fieldLabel:'SSN',
	        	  labelWidth:30,
	        	  width:'22%',
	        	  bind: {
	                  disabled: '{!cbSsn.checked}'
	              },
	        	  reference:'tfSsn'
	          },{
	        	  xtype:'tbseparator'
	          },{
	        	  xtype:'button',
	        	  text:'Refresh',
	        	  iconCls:'refresh-icon',
	        	  handler:'onRefreshButtonClick'
	          }
	          ],
		columns : [ {
			text : 'Last Name',
			dataIndex : 'lastName',
			minWidth : 150,
			flex:1
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			minWidth : 150
		},
		{
			text : 'Middle Initial',
			dataIndex : 'middleInitial',
			minWidth : 100
		},
		{
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			minWidth : 150
		}],
		bind : {
			store : '{possibleEorEmployeeMatchList}'
		},
		listeners:{
			itemclick:'onPossibleEorEmployeeSelection'
		}
	},
	{
		xtype : 'form',
		title:'EorEmployee Detail',
		layout : 'column',
		reference:'eorEmployeeDetail',
		buttonAlign:'center',
		bodyPadding:5,
		buttons:[{
			text:'Match',
			handler:'onEorEmployeeMatchBtnClick'
		}],
		items:[
		       {
		    	   columnWidth:0.3,
		    	   xtype:'container',
		    	   items:[
		    	          {
		    	        	  xtype:'displayfield',
		    	        	  fieldLabel:'SSN',
		    	        	  name:'ssn'
		    	          },{
		    	        	  xtype:'displayfield',
		    	        	  fieldLabel:'Last Name',
		    	        	  name:'lastName'
		    	          },
		    	          {
		    	        	  xtype:'displayfield',
		    	        	  fieldLabel:'Address',
		    	        	  name:'address'
		    	          },
		    	          {
		    	        	  xtype:'displayfield',
		    	        	  fieldLabel:'City',
		    	        	  name:'city'
		    	          },
		    	          {
		    	        	  xtype:'displayfield',
		    	        	  fieldLabel:'Birth Date',
		    	        	  name:'birthDate'
		    	          }
		    	          ]
		       },
		       {
		    	   columnWidth:0.3,
		    	   xtype:'container',
		    	   items:[
							{
								  xtype:'displayfield',
								  fieldLabel:'Employee Type',
								  name:'employeeType'
							},{
								  xtype:'displayfield',
								  fieldLabel:'First Name',
								  name:'firstName'
							},
							{
								  xtype:'displayfield',
								  fieldLabel:'None',
								  style:'visibility:hidden',
								  name:'None'
							},
							{
								  xtype:'displayfield',
								  fieldLabel:'State',
								  name:'state'
							},
							{
								  xtype:'displayfield',
								  fieldLabel:'Email',
								  name:'email'
							}
		    	          ]
		       },
		       {
		    	   columnWidth:0.3,
		    	   xtype:'container',
		    	   items:[
							{
								  xtype:'displayfield',
								  fieldLabel:'Pay Frequency',
								  name:'payFrequency'
							},{
								  xtype:'displayfield',
								  fieldLabel:'Middle Initial',
								  name:'middleInitial'
							},
							{
								  xtype:'displayfield',
								  fieldLabel:'None',
								  style:'visibility:hidden',
								  name:'None'
							},
							{
								  xtype:'displayfield',
								  fieldLabel:'Zip',
								  name:'zip'
							},
							{
								  xtype:'displayfield',
								  fieldLabel:'Phone',
								  name:'phone'
							}
		    	          
		    	          ]
		       }
		       ]
	}

	]
});