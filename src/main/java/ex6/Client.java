package ex6;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.ObjectInputStream;

public class Client {

    static void main() throws Exception {

        DataBase db = readStubFromFile("stub.ser");

        db.addRecord(4101, "Appen");
        db.addRecord(4102, "Ahrensburg");
        db.addRecord(4103, "Wedel");
        db.addRecord(4104, "Aumühle");
        db.addRecord(4105, "Seevetal");
        db.addRecord(4106, "Quickborn");

        System.out.println("4103: " + db.getRecord(4103));
        System.out.println("4107: " + db.getRecord(4107));
        System.out.println("Size: " + db.getSize());

        System.out.println("Index of Wedel: " + db.getIndex("Wedel"));
        System.out.println("Index of Hamburg: " + db.getIndex("Hamburg"));

        DBResult result = db.getRecordObj(4103);
        System.out.println("Key: " + result.getKey());
        System.out.println("Value: " + result.getValue());

        DBResult missing = db.getRecordObj(4107);
        System.out.println("Key: " + missing.getKey());
        System.out.println("Value: " + missing.getValue());
    }

    private static DataBase readStubFromFile(String fileName)
            throws IOException,
            ClassNotFoundException {

        FileInputStream fis = new FileInputStream(fileName);
        ObjectInputStream in = new ObjectInputStream(fis);
        DataBase remoteObj = (DataBase) in.readObject();
        in.close();
        return remoteObj;
    }
}