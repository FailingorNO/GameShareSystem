package com.gameshare;

import org.junit.jupiter.api.Test;

import java.lang.reflect.Constructor;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;

/**
 * 无第三方测试运行器时的离线执行入口：用反射调用带 @Test 的 JUnit Jupiter 测试方法。
 * （普通联网环境可直接运行 mvn test；本入口需要 scripts/run-unit-tests.ps1 提供 classpath。）
 */
public final class TestMain {
    private static final String[] TEST_CLASSES = {
            "com.gameshare.util.PasswordUtilTest",
            "com.gameshare.util.ValidationUtilTest",
            "com.gameshare.util.JspFunctionsTest",
    };

    private TestMain() {
    }

    public static void main(String[] args) throws Exception {
        int passed = 0;
        int failed = 0;
        for (String className : TEST_CLASSES) {
            Class<?> testClass = Class.forName(className);
            Constructor<?> constructor = testClass.getDeclaredConstructor();
            constructor.setAccessible(true);
            for (Method method : testClass.getDeclaredMethods()) {
                if (!method.isAnnotationPresent(Test.class)) {
                    continue;
                }
                method.setAccessible(true);
                Object instance = constructor.newInstance();
                try {
                    method.invoke(instance);
                    passed++;
                    System.out.println("PASS " + className + "." + method.getName());
                } catch (InvocationTargetException e) {
                    failed++;
                    Throwable cause = e.getTargetException();
                    System.out.println("FAIL " + className + "." + method.getName() + " -> " + cause);
                }
            }
        }
        System.out.println("Unit tests: " + passed + " passed, " + failed + " failed");
        if (failed > 0) {
            System.exit(1);
        }
    }
}
