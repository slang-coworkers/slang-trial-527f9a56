// An extra semicolon in an interface body is an empty declaration. It must not
// become an interface requirement that a conforming type fails to provide.

//TEST:SIMPLE: -target spirv -entry computeMain -stage compute -o empty-decl-in-interface.spv
//TEST:SIMPLE: -target cpp -entry computeMain -stage compute -o empty-decl-in-interface.cpp
//TEST:INTERPRET(filecheck=CHECK): -entry interpretMain

interface IFoo
{
    property float3 X { get; };
}

interface IEmpty
{
    ;
}

struct Foo : IFoo
{
    property float3 X { get { return float3(1.0, 2.0, 3.0); } }
}

struct Bar : IEmpty
{
    float3 value;
}

float3 getX<T : IFoo>(T item)
{
    return item.X;
}

float3 readX(IFoo item)
{
    return item.X;
}

void interpretMain()
{
    Foo foo;
    Bar bar;
    bar.value = float3(4.0, 5.0, 6.0);

    float3 a = getX(foo);
    // CHECK: 1.000000
    printf("%f\n", a.x);
    // CHECK: 2.000000
    printf("%f\n", a.y);
    // CHECK: 3.000000
    printf("%f\n", a.z);

    float3 b = readX(foo);
    // CHECK: 1.000000
    printf("%f\n", b.x);

    // CHECK: 9.000000
    printf("%f\n", bar.value.x + bar.value.y);
}

[shader("compute")]
[numthreads(1, 1, 1)]
void computeMain(uint3 dispatchThreadID : SV_DispatchThreadID)
{
    Foo foo;
    Bar bar;
    bar.value = float3(4.0, 5.0, 6.0);

    float3 a = readX(foo);
    float3 unused = a + bar.value;
}
