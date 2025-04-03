Ext.define('CapsPay.view.common.uploadsearch.FilesUploadedToFMSStore', {
    extend: 'Ext.data.Store',
    fields : [
        {name : 'fileName', type : 'string'},
        {name: 'uploadedOn', type: 'date',
            convert: function (v, record) {
                    if (record.data.uploadedOn == null || record.data.uploadedOn == undefined) {
                        return "";
                    } else {
                        return Ext.util.Format.date(new Date(record.data.uploadedOn), Helper.getDefaultDateTimeFormat());
                    }
            }
        },
        {name: 'fileReferenceId', type: 'string'}
    ]
});