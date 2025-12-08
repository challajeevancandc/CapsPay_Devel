Ext.define('CapsPay.view.mainview.batch.timecards.MessagesListStore', {
    extend: 'Ext.data.Store',
    alias: 'store.messagegridstore',
    fields : [
        {name : 'message', type : 'string'},
        {name : 'isResolved', type : 'int'},
        { name: 'selected', type: 'boolean'},
        { name: 'disabled', type: 'boolean'},
        {name : 'sourceId', type : 'int'},
        {name : 'importErrorId', type : 'int'},
        {name : 'isImportError', type : 'int'},
        {name : 'severity', type : 'string'},
        {name : 'isCapsValidation', type : 'int'}
    ]
});