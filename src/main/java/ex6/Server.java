package ex6;

import java.io.FileOutputStream;
import java.io.IOException;
import java.io.ObjectOutputStream;
import java.rmi.Remote;
import java.rmi.server.UnicastRemoteObject;

public class Server {

    static void main() throws Exception {

        DataBaseImpl db = new DataBaseImpl();

        Remote stub = UnicastRemoteObject.exportObject(db, 8081);

        writeStubToFile("stub.ser", stub);

        System.out.println("Server started.");

        Thread.sleep(Long.MAX_VALUE);
    }

    private static void writeStubToFile(String fileName, Remote stub)
            throws IOException {

        FileOutputStream fos = new FileOutputStream(fileName);
        ObjectOutputStream out = new ObjectOutputStream(fos);
        out.writeObject(stub);
        out.close();
    }
}
