package hu.blackbelt.judo.script.codegen.generator

import hu.blackbelt.judo.meta.expression.Expression
import hu.blackbelt.judo.meta.expression.IntegerExpression
import hu.blackbelt.judo.meta.expression.StringExpression
import hu.blackbelt.judo.meta.expression.TypeName
import hu.blackbelt.judo.meta.expression.constant.IntegerConstant
import hu.blackbelt.judo.meta.expression.constant.StringConstant
import hu.blackbelt.judo.meta.expression.numeric.IntegerArithmeticExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerOppositeExpression
import hu.blackbelt.judo.meta.expression.numeric.IntegerVariableReference
import hu.blackbelt.judo.meta.expression.numeric.Length
import hu.blackbelt.judo.meta.expression.object.ObjectVariableReference
import hu.blackbelt.judo.meta.expression.variable.IntegerVariable
import hu.blackbelt.judo.meta.expression.variable.ObjectVariable
import hu.blackbelt.judo.meta.expression.variable.Variable
import hu.blackbelt.judo.meta.script.AssignStatement
import hu.blackbelt.judo.meta.script.Assignable
import hu.blackbelt.judo.meta.script.NewStatement
import hu.blackbelt.judo.meta.script.Script
import hu.blackbelt.judo.meta.script.ScriptDeclaration
import hu.blackbelt.judo.meta.script.ScriptExpression
import hu.blackbelt.judo.meta.script.ScriptReference
import hu.blackbelt.judo.meta.script.ScriptVariableReference
import hu.blackbelt.judo.meta.script.binding.OperationBinding
import org.slf4j.LoggerFactory
import hu.blackbelt.judo.meta.expression.string.StringVariableReference
import hu.blackbelt.judo.meta.expression.variable.StringVariable
import hu.blackbelt.judo.meta.expression.string.Concatenate
import hu.blackbelt.judo.meta.script.ScriptExpressionReference
import hu.blackbelt.judo.meta.expression.object.ObjectNavigationExpression
import hu.blackbelt.judo.meta.script.ScriptStatement
import hu.blackbelt.judo.meta.script.ScriptReturnStatement
import hu.blackbelt.judo.meta.script.AddStatement
import hu.blackbelt.judo.meta.expression.collection.CollectionNavigationFromObjectExpression
import hu.blackbelt.judo.meta.script.NewStatementParameter
import hu.blackbelt.judo.meta.script.RemoveStatement
import hu.blackbelt.judo.meta.script.ScriptDeleteStatement
import hu.blackbelt.judo.meta.script.ScriptUnsetStatement
import hu.blackbelt.judo.meta.expression.AttributeSelector
import hu.blackbelt.judo.meta.expression.ObjectExpression
import java.util.UUID
import hu.blackbelt.judo.meta.expression.string.StringAttribute

class Script2JavaGenerator {

    val log = LoggerFactory.getLogger(Script2JavaGenerator)

    def generateClassName(String operationName) {
        operationName.substring(0, 1).toUpperCase + operationName.substring(1);
    }

    def generatePackageName(TypeName typeName) {
        (typeName.namespace.replaceAll("::", ".") + "." + typeName.name).toLowerCase
    }

    def String getFqName(String namespace, String name) {
        '''«namespace»::«name»'''
    }

    def String replaceSeparator(String fqName) {
        fqName.replaceAll("::", ".")
    }

    def generate(Script script, OperationBinding operationBinding) {
        val block = script.blocks.get(0)
        var boolean returned;
        val result = new StringBuilder();
        result.append('''
            package «operationBinding.typeName.generatePackageName»;
            
            import hu.blackbelt.judo.dao.api.DAO;
            import hu.blackbelt.judo.dao.api.Payload;
            import hu.blackbelt.judo.dao.api.IdentifierProvider;
            import hu.blackbelt.judo.meta.asm.runtime.AsmModel;
            import hu.blackbelt.judo.meta.asm.runtime.AsmUtils;
            
            import java.math.BigInteger;
            import java.math.BigDecimal;
            import java.util.Collections;
            import java.util.List;
            import java.util.Objects;
            import java.util.UUID;
            
            import java.util.function.Function;
            import java.util.function.Supplier;
            
            import org.eclipse.emf.ecore.EClass;
            import org.eclipse.emf.ecore.EReference;
            
            public class «operationBinding.operationName.generateClassName» implements Function<Payload, Payload> {
            
                private DAO dao;
                private IdentifierProvider idProvider;
                private AsmModel asmModel;
                
                private AsmUtils asmUtils;
            
                public «operationBinding.operationName.generateClassName»() {}
            
                
                public void setDao(DAO dao) {
                this.dao = dao;
                }
            
                public void setIdProvider(IdentifierProvider idProvider) {
                    this.idProvider = idProvider;
                }
            
                public void setAsmModel(AsmModel asmModel) {
                    this.asmModel = asmModel;
                    this.asmUtils = new AsmUtils(asmModel.getResourceSet());
                }
                
                private static class Container {
                    private Payload payload;
                    private EClass clazz;
                    private UUID uuid;
                    public Container(EClass clazz, Payload payload, UUID uuid) {
                        this.clazz = clazz;
                        this.payload = payload;
                        this.uuid = uuid;
                    }
                    public Container() { }
                }
            
                
                @Override
                public Payload apply(Payload exchange) {
                    «FOR input : script.inputs»
                    Container «input.name» = new Container();
                    «input.name».payload = (Payload) exchange.get("«input.name»");
                    «input.name».uuid = (UUID) «input.name».payload.get(idProvider.getName());
                    «input.name».clazz = asmUtils.getClassByFQName("«getFqName(input.typeName.namespace, input.typeName.name).replaceSeparator»").get();
                    «ENDFOR»
                    ''')
                    
            for (statement : block.statements) {
                result.append("// "+statement)
                result.append("\n")
                result.append(statement.generateStatement)
                result.append(";\n")
                if (statement instanceof ScriptReturnStatement) {
                    returned = true;
                }
            }
            result.append('''
                «IF !returned»return null;«ENDIF»
                     
                }
            
            }''')
            
        log.debug(result.toString)
        return result.toString;
    }

    def dispatch String referenceText(ScriptReference scriptReference) {
        scriptReference.toString
    }

    def dispatch String referenceText(ScriptVariableReference variableReference) {
        variableReference.variable.toString
    }

    def String newStatementParameterText(NewStatementParameter parameter) {
        var String assignableText;
        switch (parameter.value) {
            NewStatement: assignableText = newStatementText((parameter.value as NewStatement), parameter.isEmbedded)
            default: assignableText = parameter.value.assignableText
        }
        '''
            "«parameter.name»", «assignableText»
        '''
    }

    def String newStatementText(NewStatement newStatement, boolean embedded) {
        if (!embedded) {
            val fqName = getFqName(newStatement.namespace, newStatement.name);
            val randomUuid = UUID.randomUUID.toString.replaceAll("-", "")
            '''
                ((Supplier<Container>) () -> {        
                    EClass clazz_«randomUuid» = asmUtils.getClassByFQName("«fqName.replaceSeparator»").get();
                    Payload payload_«randomUuid» = dao.create(clazz_«randomUuid»,
                    «IF newStatement.parameters.empty»
                        Payload.empty()
                    «ELSE»
                        Payload.map(
                        «FOR param : newStatement.parameters SEPARATOR ', '»
                            «param.newStatementParameterText»
                        «ENDFOR»
                        )
                    «ENDIF»
                    );
                    UUID uuid_«randomUuid» = (UUID) payload_«randomUuid».get(idProvider.getName());
                    return new Container(clazz_«randomUuid», payload_«randomUuid», uuid_«randomUuid»);
                }).get()
            '''
        } else {
            '''
                «IF newStatement.parameters.empty»
                    Payload.empty()
                «ELSE»
                    Payload.map(
                    «FOR param : newStatement.parameters SEPARATOR ', '»
                        "«param.name»", «param.value.assignableText»
                    «ENDFOR»
                    )
                «ENDIF»
            '''
        }
    }

    def dispatch String assignableText(NewStatement newStatement) {
        return newStatementText(newStatement, false);
    }

    def dispatch String assignableText(Assignable assignable) {
        generationError(assignable)
    }

    def dispatch String assignableText(ScriptExpression scriptExpression) {
        scriptExpression.expression.expressionText
    }

    def dispatch String expressionText(Expression expression) {
        generationError(expression)
    }

    def dispatch String expressionText(ObjectVariableReference reference) {
        '''Payload.map("__identifier", «reference.variable.name».uuid)'''
    }

    def dispatch String expressionText(IntegerExpression exp) {
        switch (exp) {
            IntegerArithmeticExpression: {
                var operandText = switch (exp.operator) {
                    case ADD: 'add'
                    case SUBSTRACT: 'subtract'
                    case MODULO: 'mod'
                    case MULTIPLY: 'multiply'
                    case DIVIDE: 'divide'
                }
                '''«exp.left.expressionText».«operandText»(«exp.right.expressionText»)'''
            }
            IntegerConstant: '''BigInteger.valueOf(«exp.value.toString»)'''
            IntegerOppositeExpression: '''«exp.expression.expressionText».negate()'''
            Length: '''BigInteger.valueOf(«exp.expression.expressionText».length())'''
            IntegerVariableReference:
                exp.variable.name
            default:
                generationError(exp)
        }
    }

    def dispatch String expressionText(StringExpression expression) {
        switch (expression) {
            StringConstant: '''"«expression.value»"'''
            StringVariableReference: '''«expression.variable.name»'''
            Concatenate: '''(«expression.left.expressionText» + «expression.right.expressionText»)'''
            StringAttribute:
                '''«expression.objectExpression.lookupObjectExpression.key».payload.get("«expression.attributeName»")'''
            default:
                generationError(expression)
        }
    }

    def String generationError(Object object) {
        throw new UnsupportedOperationException("Cannot generate text from : " + object + " " + object.class)
    }

    def dispatch String generateStatement(ScriptStatement statement) {
        generationError(statement);
    }

    def Pair<String, Pair<String, String>> addRemoveReferenceText(ScriptReference ref) {
        var Pair<String, String> base;
        var String referenceName
        switch (ref) {
            ScriptExpressionReference: {
                val exp = ref.expression.expression;
                switch (exp) {
                    CollectionNavigationFromObjectExpression: {
                        referenceName = exp.referenceName
                        base = lookupObjectExpression(exp.objectExpression)
                    }
                    ObjectNavigationExpression: {
                        referenceName = exp.referenceName
                        base = lookupObjectExpression(exp.objectExpression)
                    }
                    default: generationError(exp) 
                }
            }
        }
        return base.key -> (
            base.value ->
            '''«base.key».clazz.getEAllReferences().stream().filter(r -> Objects.equals(r.getName(), "_«referenceName»")).findAny().get()''');

    }

    def Pair<String, String> lookup(ObjectNavigationExpression exp) {
        var Pair<String, String> s;
        var String result = "";
        if (exp.objectExpression instanceof ObjectNavigationExpression) {
            s = lookup(exp.objectExpression as ObjectNavigationExpression)
            result += s.value;
        } else {
            var containerName = exp.objectExpression.variableName;
            s = containerName -> "";
        }
        val String randomUuid = UUID.randomUUID.toString.replaceAll("-", "");
        var String containerName = "container_" + randomUuid
        val String payloadName = "payload_" + randomUuid;
        val String refName = "ref_" + randomUuid;
        result = '''
            «s.value»
            EReference «refName» = «s.key».clazz.getEAllReferences().stream().filter(r -> Objects.equals(r.getName(), "«exp.referenceName»")).findAny().get();
            Payload «payloadName» = (Payload) dao.getNavigationResultAt(«s.key».uuid, ref_«randomUuid»).get(0); 
            Container «containerName» = new Container(«refName».getEReferenceType(), «payloadName», (UUID) «payloadName».get(idProvider.getName()));
        '''
        return containerName -> result;
    }

    def lookupObjectExpression(ObjectExpression exp) {
        if (exp instanceof ObjectNavigationExpression) {
            return lookup(exp)
        }
        if (exp instanceof ObjectVariableReference) {
            return exp.variableName -> ""
        }
    }

    def dispatch String generateStatement(AssignStatement assignment) {
        if (assignment.reference instanceof ScriptExpressionReference) {
            val expression = (assignment.reference as ScriptExpressionReference).expression.expression;
            if (expression instanceof AttributeSelector) {
                val attributeName = expression.attributeName
                val baseString = expression.objectExpression.lookupObjectExpression
                val base = baseString.key
                val randomUuid = UUID.randomUUID.toString.replaceAll("-", "")
                val lookupString = '''Payload instance_«randomUuid» = (Payload) dao.getByIdentifier(«base».clazz, «base».uuid).get();'''
                val updateString = '''
                    instance_«randomUuid».put("«attributeName»", «assignment.value.assignableText»);
                    dao.update(«base».clazz, instance_«randomUuid»);
                '''
                return '''
                    «baseString.value»
                    «lookupString»
                    «updateString»
                '''
            } else {
                val refText = assignment.reference.addRemoveReferenceText
                val valueText = asIdCollection(assignment.value)
                return '''
                    «refText.value.key»
                    dao.setReference(«refText.value.value», «refText.key».uuid, «valueText»)
                '''
            }
        } else {
            val variableName = assignment.reference.referenceText
            '''«variableName» = «assignment.value.assignableText»'''
        }
    }
    
    def dispatch String generateStatement(ScriptUnsetStatement unsetStatement) {
        val refText = (unsetStatement.reference as ScriptExpressionReference).addRemoveReferenceText
        '''
            «refText.value.key»
            dao.unsetReference(«refText.value.value», «refText.key».uuid)
        '''
    }

    def dispatch String generateStatement(AddStatement statement) {
        val refText = statement.reference.addRemoveReferenceText
        val valueText = asIdCollection(statement.value)
        '''
            «refText.value.key»
            dao.addReferences(«refText.value.value», «refText.key».uuid, «valueText»)
        '''
    }

    def dispatch String generateStatement(RemoveStatement statement) {
        val refText = statement.reference.addRemoveReferenceText
        val valueText = asIdCollection(statement.value)
        '''
            «refText.value.key»
            dao.removeReferences(«refText.value.value», «refText.key».uuid, «valueText»)
        '''
    }

    def String asIdCollection(Assignable assignable) {
        switch (assignable) {
            ScriptExpression: {
                val exp = assignable.expression
                switch (exp) {
                    ObjectVariableReference:
                        return '''Collections.singleton(«exp.variableName».uuid)'''
                }
            }
            NewStatement: {
                return '''Collections.singleton(«assignable.assignableText».uuid)'''
            }
        }
    }

    def dispatch String generateStatement(ScriptReturnStatement statement) {
        '''
            return «statement.value.assignableText»
        '''
    }

    def dispatch String generateStatement(ScriptDeleteStatement statement) {
        val base = statement.reference.toString
        '''
            dao.delete(«base».clazz, «base».uuid)
        '''
    }


    def dispatch String generateStatement(ScriptDeclaration declaration) {
        generateDeclaration(declaration.variable)
    }
    
    def dispatch String generateStatement(NewStatement statement) {
        newStatementText(statement, false);
    }

    def dispatch String generateDeclaration(Variable variable) {
        generationError(variable)
    }

    def dispatch String generateDeclaration(IntegerVariable variable) {
        '''BigInteger «variable.name»'''
    }

    def dispatch String generateDeclaration(StringVariable variable) {
        '''String «variable.name»'''
    }

    def dispatch String generateDeclaration(ObjectVariable variable) {
        '''Container «variable.name»'''
    }

}
