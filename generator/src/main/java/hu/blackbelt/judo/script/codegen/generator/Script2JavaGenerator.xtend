package hu.blackbelt.judo.script.codegen.generator

import hu.blackbelt.judo.meta.expression.TypeName
import hu.blackbelt.judo.meta.script.AssignStatement
import hu.blackbelt.judo.meta.script.Script
import hu.blackbelt.judo.meta.script.ScriptDeclaration
import hu.blackbelt.judo.meta.script.ScriptVariableReference
import hu.blackbelt.judo.meta.script.binding.OperationBinding

class Script2JavaGenerator {

    def generateClassName(String operationName) {
        operationName.substring(0,1).toUpperCase + operationName.substring(1);
    }

    def createPackageName(TypeName typeName) {
        (typeName.namespace.replaceAll("::", ".") + "." + typeName.name).toLowerCase
    }

    def generate(Script script, OperationBinding operationBinding) {
        val block = script.blocks.get(0)
        return '''
            package «operationBinding.typeName.createPackageName»;
            
            import hu.blackbelt.judo.dao.api.DAO;
            import hu.blackbelt.judo.dao.api.Payload;
            import hu.blackbelt.judo.services.core.IdentifierProvider;
            import java.util.function.Function;
            
            
            public class «operationBinding.operationName.generateClassName» implements Function<Payload, Payload> {
            
                private DAO dao;
                private IdentifierProvider idProvider;
            
                @Override
                public Payload apply(Payload payload) {
                «FOR statement : block.statements»
                    // «statement.toString»
                    «statement.generateStatement»;
                «ENDFOR»
                return null;
                }
                
            }
            
        '''
    }

    def dispatch referenceText(ScriptVariableReference variableReference) {
        variableReference.variable
    }

    def dispatch generateStatement(AssignStatement assignment) {
        val ref = assignment.reference;
        switch (ref) {
            ScriptVariableReference: ref.variable
        }
    }

    def dispatch generateStatement(ScriptDeclaration declaration) {
        return '''Object «declaration.variable.name»'''
    }

}
