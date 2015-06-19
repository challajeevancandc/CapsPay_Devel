/*
 * Top Header view of the application
 * @author svangara
 * */
Ext.define('CapsPay.view.header.TopHeader',{
	extend:'Ext.toolbar.Toolbar',
	requires:['Ext.toolbar.Toolbar','Ext.button.Button'],
	xtype:'app-topheader',
	controller:'headerctrl',
	id:'topHeaderItemId',
	items:[
{
    xtype: 'image',
    src:'../CapsPay/resources/images/logo.png',
	width:100,
	height:25
},

{
	xtype:'label',
	cls:'fieldLbl',
	text:'Welcome : '
},
{
	xtype:'label',
	cls:'fieldLbl',
	itemId:'loggedInUserDisplayLbl',
	text:'userName'
},
{
	xtype:'tbspacer',
	width:'0.1%'
   },
{
	xtype:'button',
//	text:'Logoff',
	iconCls:'logout-icon',
	tooltip:'click to log off',
	listeners:{
		click:'onLogOffBtnClick'
	}
},
{
	xtype:'tbspacer'
  },
{
	xtype:'button',
//	text:'Help',
	iconCls:'help-icon',
	tooltip:'click to see user guide',
	listeners:{
		click:'onHelpBtnClick'
	}
}
	]
	
});